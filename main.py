import io
from fastapi import FastAPI, File, UploadFile, HTTPException
from fastapi.responses import JSONResponse
from PIL import Image
from transformers import pipeline

# FastAPI 앱 생성
app = FastAPI(
    title="Age Prediction API",
    description="MLOps 파이프라인 테스트를 위한 간단한 나이 예측 API 서버",
    version="1.0.0"
)

# 전역 변수로 모델 초기화
# MLOps 관점에서는 이 부분을 모델 레지스트리(MLflow 등) 연동으로 확장할 수 있습니다.
age_classifier = None

@app.on_event("startup")
def load_model():
    """서버 시작 시 모델을 메모리에 로드합니다."""
    global age_classifier
    print("가벼운 나이 예측 모델을 로드하는 중입니다 (HuggingFace)...")
    # nateraw/vit-age-classifier는 ViT 기반으로 나이대(예: 20-29)를 분류하는 모델입니다.
    # 첫 실행 시 자동으로 weights를 다운로드(캐싱) 합니다.
    age_classifier = pipeline("image-classification", model="nateraw/vit-age-classifier")
    print("✓ 모델 로드 완료!")

@app.get("/")
def read_root():
    return {"status": "ok", "message": "MLOps Age Prediction API is running."}

@app.post("/predict")
async def predict_age(file: UploadFile = File(...)):
    """
    이미지를 업로드 받아 나이대와 신뢰도(확률)를 반환합니다.
    """
    if not file.content_type.startswith("image/"):
        raise HTTPException(status_code=400, detail="이미지 파일만 업로드해야 합니다.")
    
    try:
        # 업로드된 파일 읽기
        contents = await file.read()
        image = Image.open(io.BytesIO(contents)).convert("RGB")
        
        # 모델 추론
        results = age_classifier(image)
        
        # 가장 확률이 높은 결과 선택
        best_prediction = results[0]
        
        return JSONResponse(status_code=200, content={
            "filename": file.filename,
            "predicted_age_group": best_prediction["label"],
            "confidence": float(best_prediction["score"])
        })
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"추론 중 에러가 발생했습니다: {str(e)}")
