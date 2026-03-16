#!/bin/sh

BETAPASSWORDPARAM=""
if [ -n "${STEAMBETAPASSWORD}" ]; then
	BETAPASSWORDPARAM="-branchpassword "${STEAMBETAPASSWORD}""
fi

# Install Resonite
${DEPOTDOWNLOADERDIR}/DepotDownloader -app ${STEAMAPPID} \
  -username "${STEAMUSERNAME}" -password "${STEAMUSERPASSWORD}" \
  -branch ${STEAMBETA} ${BETAPASSWORDPARAM} \
  -dir "${STEAMAPPDIR}" -validate

# Fix binary permissions
chmod -R +x ${STEAMAPPDIR}

# Install Dotnet
${STEAMAPPDIR}/dotnet-install.sh --verbose --channel ${DOTNETVERSION} --runtime dotnet --install-dir ${STEAMAPPDIR}/dotnet-runtime

find ${STEAMAPPDIR}/Data/Assets -type f -atime +7 -delete
find ${STEAMAPPDIR}/Data/Cache -type f -atime +7 -delete
find /Logs -type f -name *.log -atime +30 -delete
mkdir -p Headless/Migrations
exec $*
