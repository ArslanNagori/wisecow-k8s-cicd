# 1. Base image
FROM ubuntu:24.04

# 2. Install the tools used by the script
RUN apt-get update && \
    apt-get install -y fortune-mod cowsay netcat-openbsd && \
    rm -rf /var/lib/apt/lists/*

# 3. fortune and cowsay are installed in /usr/games, so add it to PATH
ENV PATH="/usr/games:${PATH}"

# 4. Working folder inside the container
WORKDIR /app

# 5. Copy the script into the container
COPY wisecow.sh .

# 6. Give the script permission to run
RUN chmod +x wisecow.sh

# 7. The app uses port 4499
EXPOSE 4499

# 8. Start the app
CMD ["./wisecow.sh"]
