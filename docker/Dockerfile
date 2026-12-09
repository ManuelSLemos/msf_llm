# ============================================================================
#  Laboratorio DKS - Desarrollo de modulos de Metasploit
#  Dos practicas: (1) stack buffer overflow  (2) inyeccion de prompt a una LLM.
#  Un unico contenedor con todo lo necesario (objetivos + atacante en localhost).
# ============================================================================
FROM kalilinux/kali-rolling

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
        metasploit-framework \
        gcc-multilib \
        gdb \
        python3 \
        python3-flask \
        netcat-traditional \
        util-linux \
        ca-certificates \
        procps vim less \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /lab
COPY src/           /lab/src/
COPY exploit/       /lab/exploit/
COPY ruby/          /lab/ruby/
COPY metasploit/    /lab/metasploit/
COPY docker/arrancar_servidor.sh /lab/arrancar_servidor.sh
COPY docker/arrancar_chatbot.sh  /lab/arrancar_chatbot.sh
COPY llm/            /lab/llm/

# Compilar el servicio vulnerable (sin canary, pila ejecutable, sin PIE)
RUN gcc -m32 -fno-stack-protector -z execstack -no-pie -fno-pie -g -O0 \
        /lab/src/vulnserver.c -o /lab/vulnserver \
    && chmod +x /lab/arrancar_servidor.sh /lab/arrancar_chatbot.sh

# Instalar el modulo de Metasploit en la ruta de usuario
RUN mkdir -p /root/.msf4/modules/exploits/linux/dks \
    && cp /lab/metasploit/vulnserver_dks_trun.rb /root/.msf4/modules/exploits/linux/dks/ \
    && mkdir -p /root/.msf4/modules/auxiliary/scanner/dks \
    && cp /lab/llm/metasploit/llm_prompt_injection_dks.rb /root/.msf4/modules/auxiliary/scanner/dks/

EXPOSE 9999 4444 5000
CMD ["sleep", "infinity"]
