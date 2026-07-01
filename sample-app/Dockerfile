# Tiny, fast-building image for the Cloud Run / ECS deploy demo.
FROM python:3.12-slim
WORKDIR /app
COPY app.py .
ENV PORT=8080
EXPOSE 8080
# Run as a non-root user (good hygiene; the agent's conventions expect it)
RUN useradd -m appuser
USER appuser
CMD ["python", "app.py"]
