#!/bin/sh
# Arranca el servicio vulnerable. 'setarch -R' desactiva ASLR SOLO para este
# proceso (sin privilegios), para que las direcciones de pila sean estables
# durante el analisis en gdb. El exploit funciona igual con ASLR activado,
# porque la direccion de retorno (JMP ESP) es fija (binario no-PIE).
echo "[*] vulnserver-dks -> escuchando en 0.0.0.0:9999  (Ctrl-C para parar)"
exec setarch -R /lab/vulnserver
