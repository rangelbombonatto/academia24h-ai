# API da Academia 24h

> Projeto de exemplo criado por IA.

API simples em FastAPI para autenticação, consulta de atividades e agendamento de horários.

## Instalação

1. Crie e ative um ambiente virtual Python:

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope Process
```

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
```

2. Instale as dependências:

```powershell
pip install -r requirements.txt
```

3. Execute a API:

```powershell
uvicorn app:app --reload --host 0.0.0.0 --port 8000
```

## Endpoints

- `POST /login`
- `GET /me`
- `GET /users` (administrador)
- `POST /users` (administrador)
- `GET /activities`
- `POST /activities` (administrador)
- `GET /bookings?user_id={id}`
- `POST /bookings`

## Observações

- A senha de login de exemplo é `senha123`
- Use `http://localhost:8000` como base URL para o frontend
- Documentação Swagger UI: `http://localhost:8000/docs`
- Documentação Redoc: `http://localhost:8000/redoc`
- OpenAPI JSON: `http://localhost:8000/openapi.json`
- Admin:
  - email: `admin@example.com`
  - senha: `senha123`
