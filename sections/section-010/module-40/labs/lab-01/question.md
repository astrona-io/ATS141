# Fix Three Problems In A Docker Project

Docker Engine runs on this machine. `/home/student/habits-141-0401` holds a small Python web application: `app.py`, a `Dockerfile` and `token.env` with the API token. The application listens on port `8000` and answers with its user ID and whether `API_TOKEN` is set. A review found three problems in the Dockerfile: the base image is not pinned, the API token ends up in the image, and the application runs as root.

1. Make every `FROM` line use the pinned official image `python:3.14.10-slim`.
2. Make sure the image contains no API token: not as an environment variable, not in its build history, not as a copied file.
3. Make the application run as a non-root user that the image sets with `USER`.
4. Build the image `habits-141-0401:1.0` and run it as the container `habits-141-0401` with port `8084` on the host published to port `8000`, passing the token at run time from `token.env`.

You are done when `wget -qO- http://127.0.0.1:8084` prints a line with `token=set` and a user ID other than `0`.

Do not change `app.py` or `token.env`. Use only the images already pulled on this machine.
