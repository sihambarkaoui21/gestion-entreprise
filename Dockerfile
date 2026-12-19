# ---------- Etape 1 : construction du jar avec Maven ----------
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app
# Copier d'abord le pom.xml seul : les dependances sont mises en cache par Docker
COPY pom.xml .
RUN mvn -B -q dependency:go-offline
# Copier ensuite le code source et construire le jar
COPY src ./src
RUN mvn -B -q clean package -DskipTests

# ---------- Etape 2 : image d'execution legere ----------
FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=build /app/target/*.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
