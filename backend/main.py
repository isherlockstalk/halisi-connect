from fastapi import FastAPI, File, Form, UploadFile
from pydantic import BaseModel
from typing import Optional
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(title="HalisiConnect BFF", version="1.0")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)
# --- LRoute de base ---
@app.get("/health")
def health():
    return {"status": "ok", "mock": True}

# --- Route pour inscription avec upload de photo) ---
@app.post("/enroll")
async def enroll(
    nom: str = Form(...),
    activite: str = Form(...),
    telephone: str = Form(...),
    selfie: UploadFile = File(...),
):
    # Ici, on simule la création d'un ID (en attendant l'API Halisi)
    taille_image = len(await selfie.read())
    return {
        "halisi_id": "HLS-DEMO-0001",
        "nom": nom,
        "activite": activite,
        "telephone": telephone,
        "taille_image_octets": taille_image,
        "status": "enrolled",
        "source": "mock"
    }

# --- Route de calcul de crédit (la vraie logique) ---
class CreditInput(BaseModel):
    halisi_id: str
    activite: str
    culture: Optional[str] = None
    surface: float
    revenu_mensuel: float
    historique: bool

@app.post("/credit/score")
@app.post("/credit/score", summary="Scoring de risque crédit adaptatif")
def credit_score(data: CreditInput):
    # --- SCORING LOCAL (MOCK) ---
    # Comme on n'a pas encore l'API Halisi, on calcule tout en local.
    score = 0.0
    
    # 1. Points selon l'activité
    if data.activite == "agriculture" or data.activite == "elevage":
        score += min(data.surface * 5, 20) 
        score += min(data.revenu_mensuel / 10, 30) 
    elif data.activite == "commerce":
        score += min(data.revenu_mensuel / 5, 30) 
        score += min(data.surface * 2, 10) 
    else:
        score += min(data.revenu_mensuel / 10, 20)
    
    # 2. Historique
    score += 30 if data.historique else 0
    
    # 3. Plafonner à 100
    score = min(score, 100)

    # 4. Déterminer le niveau
    if score >= 70:
        niveau, conseil, montant = "FAIBLE", "Excellent profil. Crédit de 300 USD conseillé.", 300
    elif score >= 40:
        niveau, conseil, montant = "MODÉRÉ", "Profil acceptable. Crédit de 150 USD conseillé.", 150
    else:
        niveau, conseil, montant = "ÉLEVÉ", "Profil risqué. Commencez par un petit crédit de 50 USD.", 50

    return {
        "score": round(score),
        "niveau": niveau,
        "conseil": conseil,
        "montant_suggere": montant,
        "source": "local_mock"
    }
    
class CreditRequest(BaseModel):
    halisi_id: str
    montant_demande: float

    
@app.post("/credit/accept", summary="Accepter l'offre de crédit")
def accept_credit(data: CreditRequest):
    # Ici, on appellerait l'API de la banque ou de M-Pesa.
    
    return {
        "status": "APPROUVE",
        "message": f"Félicitations ! Votre crédit de {data.montant_demande} USD a été approuvé.",
        "reference": "TXN-" + data.halisi_id[-4:], # Faux numéro de transaction
        "delai": "Les fonds seront débloqués sous 24h sur votre compte Mobile Money."
    }






