# Stage 1: Build WAR + jalankan unit test JUnit 5 dengan Maven & Java 17
FROM maven:3.9-eclipse-temurin-17 AS builder
WORKDIR /app

# Unduh dependensi terlebih dahulu agar cache Docker lebih cepat
COPY pom.xml .
RUN mvn -B dependency:go-offline

# Salin source code & build LensaIn.war
COPY src ./src
RUN mvn -B clean package

# Stage 2: Runtime Apache Tomcat 10.1 (Jakarta Servlet 6) + Java 17
FROM tomcat:10.1-jdk17-temurin

# Hapus aplikasi bawaan Tomcat & pasang Lensa.in sebagai ROOT.war (akses di "/")
RUN rm -rf /usr/local/tomcat/webapps/*
COPY --from=builder /app/target/LensaIn.war /usr/local/tomcat/webapps/ROOT.war

# Direktori upload persisten & optimasi memori JVM agar stabil di container 512MB (Render Free) maupun RAM lebih besar
ENV LENSAIN_UPLOAD_DIR=/data/lensain-uploads \
    CATALINA_OPTS="-XX:InitialRAMPercentage=25.0 -XX:MaxRAMPercentage=65.0 -Djava.security.egd=file:/dev/./urandom"
RUN mkdir -p /data/lensain-uploads

# Entrypoint untuk dukungan port dinamis ($PORT) & HTTPS reverse proxy (Railway/Render)
COPY docker/entrypoint.sh /usr/local/bin/lensain-entrypoint.sh
RUN chmod +x /usr/local/bin/lensain-entrypoint.sh

EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/lensain-entrypoint.sh"]
