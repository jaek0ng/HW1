FROM python:3.10-slim-bullseye

# 환경 변수 설정
# PYTHONDONTWRITEBYTECODE: 파이썬이 .pyc 파일을 쓰지 않도록 설정
# PYTHONUNBUFFERED: 파이썬 출력이 버퍼링 없이 즉시 터미널에 출력되도록 설정
# HF_HOME: HuggingFace 모델이 다운로드될 캐시 경로 지정
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    HF_HOME=/app/.cache/huggingface

# 작업 디렉토리 설정
WORKDIR /app

# 의존성 파일 복사
COPY requirements.txt .

# 1. 패키지 설치 최적화
# 머신러닝 라이브러리는 용량이 크므로 캐시를 사용하지 않아 이미지 크기를 줄입니다.
# CPU 버전의 PyTorch를 명시적으로 설치하여 불필요한 GPU 드라이버/CUDA 레이어가 
# 포함되는 것을 방지합니다. (이미지 크기 대폭 감소)
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir torch --index-url https://download.pytorch.org/whl/cpu && \
    pip install --no-cache-dir -r requirements.txt

# 애플리케이션 소스 코드 복사
COPY . .

# 2. MLOps 빌드 최적화 (Model Baking)
# 컨테이너가 시작될 때마다 모델을 매번 다운로드하면 시작 속도가 느려집니다.
# Docker 이미지 빌드 과정에서 미리 모델을 다운로드하여 이미지에 '구워버립니다(Baking)'.
RUN mkdir -p /app/.cache/huggingface && \
    python -c "from transformers import pipeline; pipeline('image-classification', model='nateraw/vit-age-classifier')"

# 3. 보안 최적화 (Non-root user)
# 보안 강화를 위해 root 계정이 아닌 일반 사용자 권한으로 애플리케이션을 실행합니다.
RUN useradd -m appuser && chown -R appuser /app
USER appuser

# 컨테이너 포트 노출
EXPOSE 8000

# 서버 실행 명령
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
