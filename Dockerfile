FROM	debian:trixie

LABEL	name=resonite-headless org.opencontainers.image.authors="panther.ru@gmail.com"

ENV CPUARCH=x64
ENV	STEAMAPPID=2519830 \
	STEAMAPP=resonite \
	DEPOTDOWNLOADERURL="https://github.com/SteamRE/DepotDownloader/releases/latest/download/DepotDownloader-linux-${CPUARCH}.zip" \
	DEPOTDOWNLOADERDIR="/opt/DepotDownloader" \
	STEAMBETA=__CHANGEME__ \
	STEAMBETAPASSWORD=__CHANGEME__ \
	STEAMUSERNAME=__CHANGEME__ \
	STEAMUSERPASSWORD=__CHANGEME__ \
	DOTNETVERSION="10.0" \
	USER=2000 \
	HOMEDIR=/home/steam
ENV	STEAMAPPDIR="${HOMEDIR}/${STEAMAPP}-headless"

# Prepare the basic environment
RUN	set -x && \
	apt -y update && \
	apt -y upgrade && \
	apt -y install curl unzip libc6-dev libfreetype6 libbrotli1 libicu76 libopus-dev libopus0 opus-tools screen btop && \
	rm -rf /var/lib/{apt,dpkg,cache}

# Add locales
RUN	apt-get update && \
	DEBIAN_FRONTEND=noninteractive apt-get install -y locales && \
	sed -i -e 's/# en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen && \
	sed -i -e 's/# en_GB.UTF-8 UTF-8/en_GB.UTF-8 UTF-8/' /etc/locale.gen && \
	dpkg-reconfigure --frontend=noninteractive locales && \
	update-locale LANG=en_US.UTF-8 && \
	update-locale LANG=en_GB.UTF-8 && \
	rm -rf /var/lib/{apt,dpkg,cache}
ENV	LANG=en_GB.UTF-8

# Create user, setup Steam Depot Downloader
RUN	groupadd --gid ${USER} steam && \
	useradd --home-dir ${HOMEDIR} \
		--create-home \
		--shell /bin/bash \
		--comment "" \
		--gid ${USER} \
		--uid ${USER} \
		steam && \
	mkdir -p ${DEPOTDOWNLOADERDIR} ${STEAMAPPDIR} /Config /Logs /Scripts && \
	cd ${DEPOTDOWNLOADERDIR} && \
	curl -L ${DEPOTDOWNLOADERURL} -o DepotDownloader.zip && \
	unzip -o DepotDownloader.zip && \
	rm DepotDownloader.zip && \
	chown -R ${USER}:${USER} ${DEPOTDOWNLOADERDIR} ${STEAMAPPDIR} /Config /Logs && \
	chmod +x ${DEPOTDOWNLOADERDIR}/DepotDownloader

COPY	--chown=${USER}:${USER} --chmod=755 ./src/setup_resonite.sh ./src/start_resonite.sh /Scripts/

# Switch to user
USER	${USER}

WORKDIR	${STEAMAPPDIR}

VOLUME ["${STEAMAPPDIR}", "/Config", "/Logs"]

STOPSIGNAL SIGINT

ENTRYPOINT ["/Scripts/setup_resonite.sh"]
CMD ["/Scripts/start_resonite.sh"]
