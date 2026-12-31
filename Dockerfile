FROM python:3.15-slim
RUN python -m pip install --no-cache-dir --only-binary=:all: remove-ai-watermarks==0.94.6
ENV PYTHONDONTWRITEBYTECODE=1 PYTHON_DOTENV_DISABLED=1
WORKDIR /tmp
