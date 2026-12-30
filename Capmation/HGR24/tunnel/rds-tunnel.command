#!/bin/zsh
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

REGION="us-east-2"
# PROFILE="mi-perfil"   # descomenta si no usas el perfil default

echo "Abriendo túnel: localhost:1521 -> df2-dev RDS:1521"
echo "Deja esta ventana abierta. Ctrl+C para cerrar el túnel."

aws ssm start-session \
  --region "$REGION" \
  --target i-04aa3a1b27c250d12 \
  --document-name AWS-StartPortForwardingSessionToRemoteHost \
  --parameters '{"host":["df2-dev.cjmqu280eh0n.us-east-2.rds.amazonaws.com"],"portNumber":["1521"],"localPortNumber":["1521"]}'
  # --profile "$PROFILE"

echo "Túnel cerrado. Enter para salir."
read
