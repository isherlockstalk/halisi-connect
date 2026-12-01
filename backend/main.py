from fastapi import FastAPI, File, Form, UploadFile
from pydantic import BaseModel
from typing import Optional
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(title="HalisiConnect BFF", version="1.0")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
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
def credit_score(data: CreditInput):
    score = 0.0
    score += min(data.revenu_mensuel / 10, 40)   # max 40 pts
    score += min(data.surface * 5, 20)           # max 20 pts
    score += 20 if data.historique else 0        # historique
    score += 10 if data.activite == "agriculture" else 5

    if score >= 70:
        niveau, conseil, montant = "FAIBLE", "Crédit de 300 USD sur 6 mois conseillé", 300
    elif score >= 40:
        niveau, conseil, montant = "MODÉRÉ", "Crédit de 150 USD sur 3 mois conseillé", 150
    else:
        niveau, conseil, montant = "ÉLEVÉ", "Commencez par un petit crédit de 50 USD", 50

    return {
        "score": round(score),
        "niveau": niveau,
        "conseil": conseil,
        "montant_suggere": montant,
        "source": "local_mock"
    }




