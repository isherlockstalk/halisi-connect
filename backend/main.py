from fastapi import FastAPI, UploadFile, File, Form, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from typing import Optional, Dict
import httpx
import os
import base64
from dotenv import load_dotenv

# Charge les variables du fichier .env
load_dotenv()

# --- CONFIGURATION HALISI ---
HALISI_BASE_URL = "https://api.halisi.ai/v1"
# La clé sera fournie demain. En attendant, on met une chaîne vide.
HALISI_KEY = os.getenv("HALISI_KEY", "VOTRE_CLE_ICI") 
USE_MOCK = os.getenv("USE_MOCK", "true").lower() == "true"

app = FastAPI(title="HalisiConnect BFF", version="2.0")

# --- CORS ---
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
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
    # Lecture de l'image et conversion en Base64
    image_bytes = await selfie.read()
    image_b64 = base64.b64encode(image_bytes).decode('utf-8')

    if USE_MOCK or HALISI_KEY == "VOTRE_CLE_ICI":
        # Mode simulation (si pas de clé ou mode mock activé)
        return {
            "halisi_id": "HLS-DEMO-001",
            "identifier": "00000000-0000-4000-8000-00000000001",
            "signature": "a1b2c3d4e5f6... (fausse signature)",
            "status": "enrolled",
            "source": "mock"
        }

    # Appel réel à l'API
    payload = {"image": image_b64}
    headers = {
        "Content-Type": "application/json",
        "Ocp-Apim-Subscription-Key": HALISI_KEY
    }

    async with httpx.AsyncClient(timeout=30) as client:
        try:
            r = await client.post(f"{HALISI_BASE_URL}/biometric-enrollment", json=payload, headers=headers)
            r.raise_for_status()
            data = r.json()
            return {
                "halisi_id": "HLS-" + data["identifier"][:8],
                "identifier": data["identifier"],
                "signature": data["signature"],
                "status": "enrolled",
                "source": "halisi_api"
            }
        except Exception as e:
            raise HTTPException(status_code=500, detail=f"Erreur API Halisi: {str(e)}")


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
    image_b64 = base64.b64encode(image_bytes).decode('utf-8')

    if USE_MOCK or HALISI_KEY == "VOTRE_CLE_ICI":
        return {"match": True, "score": 0.95, "status": "verified", "source": "mock"}

    payload = {
        "image": image_b64,
        "identifier": identifier,
        "signature": signature
    }
    headers = {
        "Content-Type": "application/json",
        "Ocp-Apim-Subscription-Key": HALISI_KEY
    }

    async with httpx.AsyncClient(timeout=30) as client:
        try:
            r = await client.post(f"{HALISI_BASE_URL}/biometric-verification", json=payload, headers=headers)
            r.raise_for_status()
            return r.json()
        except Exception as e:
            raise HTTPException(status_code=500, detail=f"Erreur API Halisi: {str(e)}")


# ==========================================
# 3. ÉVALUATION DU CRÉDIT
# ==========================================
class CreditInput(BaseModel):
    halisi_id: str
    loan_amount: float
    annual_income: float
    answers: Dict[str, str] # Les 10 réponses du chatbot

@app.post("/credit/score", summary="Scoring de risque crédit")
async def credit_score(data: CreditInput):
    if USE_MOCK or HALISI_KEY == "VOTRE_CLE_ICI":
        # Fallback qui simule le format de l'API Halisi
        return {
            "loan_type": "Small Business Growth",
            "riskLevel": "medium",
            "final_risk_level": "Medium Risk",
            "final_interest_rate": "22%",
            "decision_reason": "Mode simulation. L'API réelle calculera le vrai score.",
            "advisory": "Ceci est un test de démonstration.",
            "source": "mock"
        }



    payload = {
        "currency": "USD",
        "loan_amount": data.loan_amount,
        "annual_income": data.annual_income,
        "answers": data.answers
    }
    headers = {
        "Content-Type": "application/json",
        "Ocp-Apim-Subscription-Key": HALISI_KEY
    }

    async with httpx.AsyncClient(timeout=30) as client:
        try:
            r = await client.post(f"{HALISI_BASE_URL}/credit-risk-assessment", json=payload, headers=headers)
            r.raise_for_status()
            return r.json()
        except Exception as e:
            raise HTTPException(status_code=500, detail=f"Erreur API Halisi: {str(e)}")
# ==========================================
# 4. ACCEPTATION DU CRÉDIT (Simulation)
# ==========================================
class CreditRequest(BaseModel):
    halisi_id: str
    montant_demande: float

@app.post("/credit/accept", summary="Accepter l'offre de crédit")
def accept_credit(data: CreditRequest):
    return {
        "status": "APPROUVE",
        "message": f"Félicitations ! Votre crédit de {data.montant_demande} USD a été approuvé.",
        "reference": "TXN-" + data.halisi_id[-4:],
        "delai": "Les fonds seront débloqués sous 24h sur votre compte Mobile Money."
    }



# ==========================================
# ROUTE DE SANTÉ
# ==========================================
@app.get("/health")
def health():
    return {"status": "ok", "mock": USE_MOCK, "has_key": HALISI_KEY != "VOTRE_CLE_ICI"}






