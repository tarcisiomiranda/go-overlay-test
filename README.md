# Go-Overlay Demo

Demo de aplicação full-stack gerenciada pelo **go-overlay**, mostrando a orquestração de múltiplos serviços:

- **FastAPI** (Backend) na porta 8000
- **React + Vite** (Frontend) servido pelo **Bun** na porta 3000
- **Caddy** como reverse proxy na porta 80

## Estrutura do Projeto

```
.
├── backend/
│   └── app/
│       └── main.py          # API FastAPI
├── frontend/
│   ├── src/
│   │   ├── App.jsx         # Componente principal React
│   │   ├── main.jsx        # Entry point
│   │   └── index.css       # Estilos Tailwind
│   ├── index.html
│   ├── package.json
│   ├── vite.config.js
│   └── tailwind.config.js
├── Dockerfile
├── Caddyfile               # Configuração do reverse proxy
└── services.toml           # Configuração do go-overlay
```

## Como Executar

### Desenvolvimento Local (sem Docker)

1. **Backend (FastAPI)**:
```bash
cd backend
pip install fastapi uvicorn
uvicorn app.main:app --reload --port 8000
```

2. **Frontend (Bun + Vite)**:
```bash
cd frontend
bun install
bun run dev
```

### Produção com Docker + go-overlay

```bash
# Build da imagem
docker build -t go-overlay-demo .

# Executar container
docker run -p 80:80 -p 8000:8000 -p 3000:3000 go-overlay-demo
```

Acesse: `http://localhost`

## Endpoints da API

- `GET /api/health` - Status de saúde do backend
- `GET /api/users` - Lista de usuários

## Tecnologias

- **Backend**: FastAPI + Uvicorn
- **Frontend**: React 18 + Vite + Tailwind CSS
- **Runtime**: Bun
- **Reverse Proxy**: Caddy
- **Process Manager**: go-overlay

## Go-Overlay Services

O `services.toml` configura 4 serviços:

1. **db-migration** - Migrações do banco (exemplo, não ativo)
2. **fastapi-backend** - API backend
3. **bun-frontend** - Servidor frontend
4. **caddy-proxy** - Reverse proxy

O go-overlay gerencia o ciclo de vida, dependências e ordem de inicialização de todos os serviços.
