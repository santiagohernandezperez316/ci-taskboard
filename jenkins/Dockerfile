FROM jenkins/jenkins:lts-jdk21

USER root

# Cliente Docker + plugin compose (el motor es el del host, vía docker.sock)
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl \
 && install -m 0755 -d /etc/apt/keyrings \
 && curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc \
 && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] \
https://download.docker.com/linux/debian $(. /etc/os-release && echo $VERSION_CODENAME) stable" \
    > /etc/apt/sources.list.d/docker.list \
 && apt-get update \
 && apt-get install -y --no-install-recommends docker-ce-cli docker-compose-plugin \
 && rm -rf /var/lib/apt/lists/*

# .NET 8 SDK dentro de Jenkins.
# Con Docker-outside-of-Docker, "agent { docker { reuseNode true } }" monta un workspace
# que NO existe en el host (vive en el volumen jenkins_home), así que el SDK se instala aquí.
ENV DOTNET_ROOT=/usr/share/dotnet \
    DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1 \
    DOTNET_CLI_TELEMETRY_OPTOUT=1 \
    DOTNET_NOLOGO=1
RUN curl -fsSL https://dot.net/v1/dotnet-install.sh -o /tmp/dotnet-install.sh \
 && bash /tmp/dotnet-install.sh --channel 8.0 --install-dir /usr/share/dotnet \
 && ln -s /usr/share/dotnet/dotnet /usr/local/bin/dotnet \
 && rm /tmp/dotnet-install.sh \
 && dotnet --info

ENV JENKINS_UC_DOWNLOAD_URL=https://archives.jenkins.io/plugins

USER jenkins
RUN jenkins-plugin-cli --plugins \
    workflow-aggregator git github github-branch-source docker-workflow \
    credentials-binding junit pipeline-stage-view timestamper ws-cleanup
