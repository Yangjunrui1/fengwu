# Dockerfile：后端镜像，基于 temurin-17-jre，非 root 运行并带健康检查
FROM eclipse-temurin:17-jre-jammy

ENV TZ=Asia/Shanghai \
    LANG=C.UTF-8 \
    JAVA_OPTS="-Xms256m -Xmx512m"

WORKDIR /app
COPY fengwu-backend-1.0.0.jar app.jar

RUN groupadd -r app && useradd -r -g app app \
    && mkdir -p /app/uploads && chown -R app:app /app
USER app

EXPOSE 8080

HEALTHCHECK --interval=15s --timeout=3s --start-period=40s --retries=5 \
  CMD wget -qO- http://127.0.0.1:8080/api/public/overview >/dev/null || exit 1

ENTRYPOINT ["sh", "-c", "exec java $JAVA_OPTS -jar /app/app.jar"]
