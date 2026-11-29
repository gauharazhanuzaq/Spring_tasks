# ---------- Stage 1: build ----------
FROM eclipse-temurin:25-jdk AS build
WORKDIR /workspace

# сначала только файлы сборки: слой с зависимостями кэшируется,
# пока pom.xml не изменился
COPY mvnw pom.xml ./
COPY .mvn .mvn
RUN chmod +x mvnw && ./mvnw -B dependency:go-offline

# потом исходники
COPY src src
RUN ./mvnw -B clean package -DskipTests

# ---------- Stage 2: run ----------
FROM eclipse-temurin:25-jre
WORKDIR /app

# запуск не от root
RUN useradd --system --create-home appuser
COPY --from=build /workspace/target/*.jar app.jar
USER appuser

EXPOSE 8081
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75", "-jar", "/app/app.jar"]