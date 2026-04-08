# MLOps 나이 예측 API 서버

이 프로젝트는 나만의 컴퓨터를 서버로 사용하여 MLOps 파이프라인의 기초(Serving)를 구성할 수 있도록 준비된 간단한 FastAPI 애플리케이션입니다.

## 📌 실행 방법

1. **가상 환경 생성 및 활성화 (권장)**
   ```bash
   python -m venv venv
   .\venv\Scripts\activate
   ```

2. **의존성 패키지 설치**
   ```bash
   pip install -r requirements.txt
   ```

3. **FastAPI 서버 실행**
   ```bash
   uvicorn main:app --reload --host 0.0.0.0 --port 8000
   ```
   * 서버가 실행될 때 HuggingFace에서 필요한 모델 가중치를 자동으로 다운로드 및 캐시합니다. 첫 실행에는 시간이 조금 걸릴 수 있습니다.

## 🧪 API 테스트 방법

- **Swagger UI (웹 브라우저 접속)**
  브라우저에서 `http://localhost:8000/docs` 로 접속하여 `/predict` 엔드포인트에 테스트 이미지를 직접 업로드하고 결과를 확인할 수 있습니다.

- **Curl을 이용한 터미널 테스트**
  서버가 실행 중인 상태에서 터미널을 열고 다음 명령어를 실행해보세요.
  ```bash
  curl -X 'POST' \
    'http://localhost:8000/predict' \
    -H 'accept: application/json' \
    -H 'Content-Type: multipart/form-data' \
    -F 'file=@테스트할_이미지_경로.jpg'
  ```

## 🚀 파이프라인 고도화(Next Steps)
- **CI/CD 연동**: GitHub Actions를 이용하여 코드가 커밋되면 자동으로 Docker 이미지를 빌드하도록 설정해 보세요.
- **Dockerizing**: 이 애플리케이션을 `Dockerfile` 로 감싸서 컨테이너로 실행해 보는 것을 추천합니다.
- **Model Registry**: MLflow 등을 도입하여 `startup` 시 특정 버전의 모델을 받아오도록 기능을 확장해 보세요.
