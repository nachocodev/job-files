#!/bin/zsh
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

REGION="us-east-2"
# PROFILE="mi-perfil"   # descomenta si no usas el perfil default

echo "*** PRODUCCION ***"
echo "Abriendo túnel: localhost:1522 -> df2 (PROD) RDS:1521"
echo "Deja esta ventana abierta. Ctrl+C para cerrar el túnel."

aws ssm start-session \
  --region "$REGION" \
  --target i-0583d349b07f3e2d5 \
  --document-name AWS-StartPortForwardingSessionToRemoteHost \
  --parameters '{"host":["df2.cjmqu280eh0n.us-east-2.rds.amazonaws.com"],"portNumber":["1521"],"localPortNumber":["1522"]}'
  # --profile "$PROFILE"

echo "Túnel cerrado. Enter para salir."
read
