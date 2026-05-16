FROM alpine:latest
WORKDIR /app
COPY . .
EXPOSE 5000
CMD ["sh"]
