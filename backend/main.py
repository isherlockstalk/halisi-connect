from fastapi import FastAPI, UploadFile, File, Form, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from typing import Dict
import httpx
import os
import base64
from dotenv import load_dotenv

# Charge les variables du fichier .env
load_dotenv()

# --- CONFIGURATION HALISI ---
HALISI_BASE_URL = "https://halisi.ai"
DEFAULT_PLACEHOLDER = "VOTRE_CLE_ICI"
HALISI_KEY = os.getenv("HALISI_KEY", DEFAULT_PLACEHOLDER).strip()
USE_MOCK = os.getenv("USE_MOCK", "false").lower() == "true"

# Passez à True si l'API Halisi exige le préfixe "data:image/jpeg;base64,..."
BASE64_WITH_PREFIX = os.getenv("BASE64_WITH_PREFIX", "false").lower() == "true"

app = FastAPI(title="HalisiConnect BFF", version="2.1")

# --- CORS ---
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

# --- UTILITAIRES ---
def is_mock_mode() -> bool:
    return USE_MOCK or not HALISI_KEY or HALISI_KEY == DEFAULT_PLACEHOLDER

def get_halisi_headers() -> Dict[str, str]:
    return {
        "Content-Type": "application/json",
        "Ocp-Apim-Subscription-Key": HALISI_KEY,
    }

def encode_image(image_bytes: bytes, content_type: str | None) -> str:
    b64_str = base64.b64encode(image_bytes).decode("utf-8")
    if BASE64_WITH_PREFIX:
        mime = content_type if content_type else "image/jpeg"
        return f"data:{mime};base64,{b64_str}"
    return b64_str

async def call_halisi_api(endpoint: str, payload: dict) -> dict:
    async with httpx.AsyncClient(timeout=30.0) as client:
        try:
            response = await client.post(
                f"{HALISI_BASE_URL}{endpoint}",
                json=payload,
                headers=get_halisi_headers(),
            )
            response.raise_for_status()
            return response.json()
        except httpx.HTTPStatusError as e:
            # Affiche l'erreur exacte dans les logs du serveur et la renvoie au client
            print(f"[HALISI ERROR] {e.response.status_code} - {e.response.text}")
            raise HTTPException(
                status_code=e.response.status_code,
                detail=f"Erreur API Halisi ({e.response.status_code}): {e.response.text}",
            )
        except httpx.RequestError as e:
            print(f"[NETWORK ERROR] {str(e)}")
            raise HTTPException(
                status_code=503,
                detail=f"Impossible de joindre l'API Halisi : {str(e)}",
            )


# ==========================================
# 1. INSCRIPTION BIOMÉTRIQUE (KYC)
# ==========================================
@app.post("/enroll", summary="Inscription KYC avec API Halisi")
async def enroll(
    nom: str = Form(...),
    activite: str = Form(...),
    telephone: str = Form(...),
    selfie: UploadFile = File(...),
):
    image_bytes = await selfie.read()
    if not image_bytes:
        raise HTTPException(status_code=400, detail="L'image du selfie est vide.")

    image_b64 = encode_image(image_bytes, selfie.content_type)

    if is_mock_mode():
        return {
            "halisi_id": "HLS-DEMO-001",
            "identifier": "00000000-0000-4000-8000-000000000001",
            "signature": "a1b2c3d4e5f6... (fausse signature)",
            "status": "enrolled",
            "source": "mock",
        }

    data = await call_halisi_api("/biometric-enrollment", {"image": image_b64})

    return {
        "halisi_id": f"HLS-{data['identifier'][:8]}",
        "identifier": data["identifier"],
        "signature": data["signature"],
        "status": "enrolled",
        "source": "halisi_api",
    }


# ==========================================
# 2. VÉRIFICATION BIOMÉTRIQUE
# ==========================================
@app.post("/verify", summary="Vérification faciale")
async def verify(
    identifier: str = Form(...),
    signature: str = Form(...),
    selfie: UploadFile = File(...),
):
    image_bytes = await selfie.read()
    if not image_bytes:
        raise HTTPException(status_code=400, detail="L'image du selfie est vide.")

    image_b64 = encode_image(image_bytes, selfie.content_type)

    if is_mock_mode():
        return {"match": True, "score": 0.95, "status": "verified", "source": "mock"}

    payload = {
        "image": image_b64,
        "identifier": identifier,
        "signature": signature,
    }
    return await call_halisi_api("/biometric-verification", payload)


# ==========================================
# 3. ÉVALUATION DU CRÉDIT
# ==========================================
class CreditInput(BaseModel):
    halisi_id: str
    loan_amount: float = Field(..., gt=0)
    annual_income: float = Field(..., ge=0)
    answers: Dict[str, str]


@app.post("/credit/score", summary="Scoring de risque crédit")
async def credit_score(data: CreditInput):
    if is_mock_mode():
        return {
            "loan_type": "Small Business Growth",
            "riskLevel": "medium",
            "final_risk_level": "Medium Risk",
            "final_interest_rate": "22%",
            "decision_reason": "Mode simulation. L'API réelle calculera le vrai score.",
            "advisory": "Ceci est un test de démonstration.",
            "source": "mock",
        }

    payload = {
        "currency": "USD",
        "loan_amount": data.loan_amount,
        "annual_income": data.annual_income,
        "answers": data.answers,
    }
    return await call_halisi_api("/credit-risk-assessment", payload)


# ==========================================
# 4. ACCEPTATION DU CRÉDIT (Simulation)
# ==========================================
class CreditRequest(BaseModel):
    halisi_id: str
    montant_demande: float = Field(..., gt=0)


@app.post("/credit/accept", summary="Accepter l'offre de crédit")
def accept_credit(data: CreditRequest):
    return {
        "status": "APPROUVE",
        "message": f"Félicitations ! Votre crédit de {data.montant_demande} USD a été approuvé.",
        "reference": f"TXN-{data.halisi_id[-4:]}",
        "delai": "Les fonds seront débloqués sous 24h sur votre compte Mobile Money.",
    }


# ==========================================
# ROUTE DE SANTÉ
# ==========================================
@app.get("/health")
def health():
    return {
        "status": "ok",
        "mock_active": is_mock_mode(),
        "has_key": bool(HALISI_KEY and HALISI_KEY != DEFAULT_PLACEHOLDER),
    }
