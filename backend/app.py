# -*- coding: utf-8 -*-
from fastapi import FastAPI, HTTPException, Header
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel, EmailStr
from typing import List, Optional, Dict, Any
from datetime import datetime

class UTF8JSONResponse(JSONResponse):
    media_type = "application/json; charset=utf-8"

class Billing(BaseModel):
    plan: str
    invoice_name: str
    invoice_email: EmailStr
    status: str = "Ativo"
    due_day: int = 5

class User(BaseModel):
    id: int
    name: str
    email: EmailStr
    role: str = "user"
    plan: Optional[str] = None
    billing: Optional[Billing] = None

class UserCreate(BaseModel):
    name: str
    email: EmailStr
    password: str
    role: Optional[str] = "user"
    plan: Optional[str] = None
    billing: Optional[Billing] = None

class LoginRequest(BaseModel):
    email: EmailStr
    password: str

class LoginResponse(BaseModel):
    user: User
    token: str

class Activity(BaseModel):
    id: int
    name: str
    description: str
    duration_minutes: int
    schedule: List[str]

class ActivityCreate(BaseModel):
    name: str
    description: str
    duration_minutes: int
    schedule: List[str]

class BookingRequest(BaseModel):
    user_id: int
    activity_id: int
    date: str
    time: str

class Booking(BaseModel):
    id: int
    user_id: int
    activity_id: int
    date: str
    time: str
    created_at: datetime

app = FastAPI(
    title="Academia 24h API",
    description="API simples para login, administração e agendamento de horários",
    version="1.0.0",
    default_response_class=UTF8JSONResponse,
    docs_url="/docs",
    redoc_url="/redoc",
    openapi_url="/openapi.json",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

users: List[Dict[str, Any]] = [
    {
        "id": 0,
        "name": "Administrador",
        "email": "admin@example.com",
        "role": "admin",
        "password": "senha123",
        "plan": "Plano Empresarial",
        "billing": {
            "plan": "Plano Empresarial",
            "invoice_name": "Academia 24h",
            "invoice_email": "admin@example.com",
            "status": "Ativo",
            "due_day": 1,
        },
    },
    {
        "id": 1,
        "name": "Carlos Silva",
        "email": "carlos@example.com",
        "role": "user",
        "password": "senha123",
        "plan": "Plano Básico",
        "billing": {
            "plan": "Plano Básico",
            "invoice_name": "Carlos Silva",
            "invoice_email": "carlos@example.com",
            "status": "Ativo",
            "due_day": 5,
        },
    },
    {
        "id": 2,
        "name": "Mariana Souza",
        "email": "mariana@example.com",
        "role": "user",
        "password": "senha123",
        "plan": "Plano Premium",
        "billing": {
            "plan": "Plano Premium",
            "invoice_name": "Mariana Souza",
            "invoice_email": "mariana@example.com",
            "status": "Ativo",
            "due_day": 10,
        },
    },
]

activities: List[Activity] = [
    Activity(
        id=1,
        name="Musculação",
        description="Treino livre com equipamentos de musculação 24h.",
        duration_minutes=60,
        schedule=["06:00", "08:00", "10:00", "12:00", "14:00", "16:00", "18:00", "20:00", "22:00"],
    ),
    Activity(
        id=2,
        name="Aula de Spinning",
        description="Aula motivadora com bicicletas ergométricas e música.",
        duration_minutes=45,
        schedule=["07:00", "09:00", "11:00", "13:00", "17:00", "19:00", "21:00"],
    ),
    Activity(
        id=3,
        name="Treino Funcional",
        description="Circuito com exercícios funcionais para força e flexibilidade.",
        duration_minutes=50,
        schedule=["06:30", "08:30", "10:30", "14:30", "16:30", "18:30", "20:30"],
    ),
]

bookings: List[Booking] = []


def get_user_by_email(email: str) -> Optional[Dict[str, Any]]:
    return next((user for user in users if user["email"] == email), None)


def get_user_by_token(token: str) -> Optional[Dict[str, Any]]:
    if token.startswith("token-"):
        user_id = token.split("token-")[-1]
        return next((user for user in users if str(user["id"]) == user_id), None)
    return None


def get_current_user(authorization: Optional[str]) -> Optional[Dict[str, Any]]:
    if not authorization:
        return None
    token = authorization.replace("Bearer ", "").strip()
    return get_user_by_token(token)


def require_admin(authorization: Optional[str]) -> Dict[str, Any]:
    current = get_current_user(authorization)
    if current is None or current.get("role") != "admin":
        raise HTTPException(status_code=401, detail="Acesso de administrador necessário")
    return current


def public_user(user: Dict[str, Any]) -> User:
    return User(
        id=user["id"],
        name=user["name"],
        email=user["email"],
        role=user.get("role", "user"),
        plan=user.get("plan"),
        billing=user.get("billing"),
    )


@app.get("/status")
def status():
    return {"status": "online", "message": "API da academia 24h funcionando"}


@app.post("/login", response_model=LoginResponse)
def login(payload: LoginRequest):
    user = get_user_by_email(payload.email)
    if user is None:
        raise HTTPException(status_code=404, detail="Usuário não encontrado")
    if user["password"] != payload.password:
        raise HTTPException(status_code=401, detail="Senha inválida")
    return LoginResponse(user=public_user(user), token=f"token-{user['id']}")


@app.get("/me", response_model=User)
def me(authorization: Optional[str] = Header(None, alias="Authorization")):
    current = get_current_user(authorization)
    if current is None:
        raise HTTPException(status_code=401, detail="Token inválido")
    return public_user(current)


@app.get("/users", response_model=List[User])
def get_users(authorization: Optional[str] = Header(None, alias="Authorization")):
    require_admin(authorization)
    return [public_user(user) for user in users]


@app.post("/users", response_model=User)
def create_user(payload: UserCreate, authorization: Optional[str] = Header(None, alias="Authorization")):
    require_admin(authorization)
    if get_user_by_email(payload.email) is not None:
        raise HTTPException(status_code=400, detail="E-mail já cadastrado")
    user_id = max(user["id"] for user in users) + 1 if users else 1
    new_user = {
        "id": user_id,
        "name": payload.name,
        "email": payload.email,
        "role": payload.role or "user",
        "password": payload.password,
        "plan": payload.plan,
        "billing": payload.billing.dict() if payload.billing else None,
    }
    users.append(new_user)
    return public_user(new_user)


@app.get("/activities", response_model=List[Activity])
def get_activities():
    return activities


@app.post("/activities", response_model=Activity)
def create_activity(payload: ActivityCreate, authorization: Optional[str] = Header(None, alias="Authorization")):
    require_admin(authorization)
    activity_id = max(activity.id for activity in activities) + 1 if activities else 1
    activity = Activity(
        id=activity_id,
        name=payload.name,
        description=payload.description,
        duration_minutes=payload.duration_minutes,
        schedule=payload.schedule,
    )
    activities.append(activity)
    return activity


@app.get("/bookings", response_model=List[Booking])
def get_bookings(user_id: Optional[int] = None):
    if user_id is None:
        return bookings
    return [booking for booking in bookings if booking.user_id == user_id]


@app.post("/bookings", response_model=Booking)
def create_booking(payload: BookingRequest):
    user = next((user for user in users if user["id"] == payload.user_id), None)
    if user is None:
        raise HTTPException(status_code=404, detail="Usuário não encontrado")

    activity = next((activity for activity in activities if activity.id == payload.activity_id), None)
    if activity is None:
        raise HTTPException(status_code=404, detail="Atividade não encontrada")

    if payload.time not in activity.schedule:
        raise HTTPException(status_code=400, detail="Horário indisponível para esta atividade")

    booking = Booking(
        id=len(bookings) + 1,
        user_id=payload.user_id,
        activity_id=payload.activity_id,
        date=payload.date,
        time=payload.time,
        created_at=datetime.utcnow(),
    )
    bookings.append(booking)
    return booking
