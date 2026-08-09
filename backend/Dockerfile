# Use the official Python image
FROM python:3.11-slim

# Set working directory
WORKDIR /app

# Prevent Python from writing .pyc files and enable unbuffered logging
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# Install system dependencies (needed for asyncpg / psycopg2)
RUN apt-get update && apt-get install -y \
    build-essential \
    libpq-dev \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements first for better caching
COPY requirements.txt .

# Install dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Copy the application code
COPY . .

# Expose port (DigitalOcean uses 8080 by default in App Platform, but we can set it to 80)
EXPOSE 80

# Command to run the application using uvicorn (FastAPI standard)
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "80"]
