# AEQUITAS Docker setup

These files are intended to be copied into the **AEQUITAS project root** (the folder that contains `backend/` and `frontend/`).

## Before building

1. Install and start Docker Desktop.
2. Confirm the project has `backend/`, `frontend/`, and `backend/requirements.txt`.
3. Keep your existing `backend/.env` private. It must contain a valid `MONGO_URI` for the MongoDB database used by AEQUITAS. Do not commit or share this file.
4. The application currently has frontend pages with a hard-coded Render API origin. For local Docker use, change the API constant in `frontend/login.html`, `frontend/tracker.html`, `frontend/entrix.html`, `frontend/admin.html`, `frontend/driver.html`, `frontend/driver_onboarding.html`, and `frontend/packages.html` from:

   `const API = 'https://aequitas-new.onrender.com';`

   to:

   `const API = window.location.origin;`

   In `frontend/entrix.html`, also change:

   `const TRACKER_PAGE = 'https://aequitas-new.onrender.com/tracker.html';`

   to:

   `const TRACKER_PAGE = `${window.location.origin}/tracker.html`;`

   This makes browser requests go to the same host/port serving the frontend.

## Start

Run these commands from the AEQUITAS project root:

```powershell
docker compose up --build
```

Open:

- App: http://localhost:5000/
- Login: http://localhost:5000/login.html
- Health: http://localhost:5000/health

Stop with `Ctrl+C`, or run `docker compose down` in another terminal.

## Useful commands

```powershell
# Rebuild after changing Python dependencies or Dockerfile
docker compose up --build

# Follow application logs
docker compose logs -f aequitas

# Check container status
docker compose ps

# Stop and remove the container (database data remains in MongoDB)
docker compose down
```

## Notes

- The Flask app serves pages from `/app/frontend` and listens on port 5000. The container therefore publishes `5000:5000`.
- `backend/db.py` reads `MONGO_URI` and selects the `aequitas` database. This setup expects the MongoDB instance already configured in `backend/.env` (for example, MongoDB Atlas); it does not create a second MongoDB database container.
- `backend/requirements.txt` in the supplied ZIP is UTF-16 LE. The Dockerfile converts it to UTF-8 before installing packages.
- The supplied `backend/.env` contains credentials/secrets. Never bake it into the image or publish it. Compose injects it at runtime using `env_file`.
- The supplied `backend/app.py` has a development `app.run(..., debug=True)` block, but the container uses Gunicorn instead.
- If `MONGO_URI` is an Atlas URI, allow the machine/network running Docker in the Atlas Network Access settings. Do not expose MongoDB publicly with `0.0.0.0/0` unless you understand the security risk.
