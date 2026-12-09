# Laboratorio DKS — Desarrollo de un módulo de Metasploit (Stack Buffer Overflow)

**Asignatura:** Seguridad Ofensiva · Máster en Ciberseguridad (KSchool / DKS)
**Sesión:** Metasploit — Parte III · *segunda hora (práctica, parte Linux)*

> ⚠️ **Solo uso educativo.** Todo el material está pensado para ejecutarse dentro
> de un contenedor Docker **aislado**. El servicio `vulnserver-dks` es
> deliberadamente vulnerable: no lo expongas a ninguna red real.

## Idea del laboratorio

Partimos de un servicio de red vulnerable a un **stack buffer overflow** y recorremos
el camino completo:

1. **¿Cómo es Ruby?** — mini-intro al lenguaje en el que se programan los módulos.
2. **Exploit a mano** — detectar el fallo, calcular el *offset*, localizar un `JMP ESP`,
   añadir NOPs y *shellcode*, y conseguir una *shell*.
3. **Automatizarlo** — convertir ese exploit manual en un **módulo de Metasploit** en Ruby.

Esto es exactamente lo que plantean las diapositivas 6–10 de la presentación
(composición del payload: `offset + dir(JMP ESP) + NOPs + Shellcode`).

**Hay dos prácticas** con ese mismo esquema, para tener material de sobra:
- **Práctica 1 (principal):** stack buffer overflow contra un servicio en C.
- **Práctica 2 (ampliación):** inyección de prompt contra un chatbot con una LLM, automatizada como **módulo auxiliar** de Metasploit.

## Estructura

```
lab-metasploit-dks/
├── src/vulnserver.c              # servicio TCP vulnerable (C, 32 bits)
├── exploit/
│   ├── paso1_deteccion.py        # fuzzing: detectar el desbordamiento
│   ├── paso2_offset.py           # patrón cíclico para hallar el offset
│   ├── paso3_badchars.py         # comprobación de badchars
│   ├── exploit_manual.py         # exploit manual completo -> shell (execve /bin/sh)
│   └── exploit_reverse.py        # variante con shellcode msfvenom (shell inverso)
├── ruby/01_intro_ruby.rb         # intro a Ruby orientada a módulos MSF
├── metasploit/vulnserver_dks_trun.rb   # MÓDULO de Metasploit del BOF (exploit)
├── llm/                          # === PRÁCTICA 2: exploit contra una LLM ===
│   ├── app/chatbot_dks.py        # chatbot vulnerable (inyección de prompt, OWASP LLM01)
│   ├── exploit/exploit_llm_manual.py       # inyección a mano que filtra el secreto
│   └── metasploit/llm_prompt_injection_dks.rb  # MÓDULO auxiliar de Metasploit
├── docker/
│   ├── Dockerfile                # imagen del laboratorio (Kali + MSF + toolchain)
│   ├── docker-compose.yml
│   ├── arrancar_servidor.sh      # arranca el servicio BOF (puerto 9999)
│   └── arrancar_chatbot.sh       # arranca el chatbot LLM (puerto 5000)
├── GUION_INSTRUCTOR.md           # guion paso a paso para impartir la clase
├── ENUNCIADO_PRACTICA.md         # enunciado para los alumnos
└── README.md
```

## Puesta en marcha (hazlo ANTES de clase)

La imagen descarga Kali + Metasploit (~2–3 GB la primera vez). Constrúyela con antelación:

```bash
cd lab-metasploit-dks/docker
docker compose build
docker compose up -d
```

Abre una shell en el laboratorio (puedes abrir varias en paralelo):

```bash
docker compose exec lab bash
```

### Flujo de trabajo (dos terminales)

**Terminal 1 — arrancar el servicio vulnerable:**
```bash
docker compose exec lab /lab/arrancar_servidor.sh
```

**Terminal 2 — atacar (localhost):**
```bash
docker compose exec lab bash
cd /lab/exploit
python3 exploit_manual.py 127.0.0.1 9999
```

El servicio también queda publicado en `localhost:9999` del host.

### Práctica 2 (LLM)

```bash
# Terminal 1 — chatbot vulnerable
docker compose exec lab /lab/arrancar_chatbot.sh        # http://127.0.0.1:5000

# Terminal 2 — atacar
docker compose exec lab bash
python3 /lab/llm/exploit/exploit_llm_manual.py 127.0.0.1 5000
#   ...o con Metasploit:
msfconsole -q -x "use auxiliary/scanner/dks/llm_prompt_injection_dks; set RHOSTS 127.0.0.1; set RPORT 5000; run; exit"
```

El chatbot usa por defecto un **modelo simulado** (modo `demo`): reproducible, sin GPU ni
descargas. Para un modelo real, dentro del contenedor: `ollama serve &`,
`ollama pull qwen2.5:0.5b`, y arranca con `LLM_BACKEND=ollama OLLAMA_MODEL=qwen2.5:0.5b /lab/arrancar_chatbot.sh`.

## Valores de referencia (ya validados)

| Dato              | Valor        | Cómo se obtiene                              |
|-------------------|--------------|----------------------------------------------|
| Offset hasta EIP  | **512**      | `paso2_offset.py` + `msf-pattern_offset`     |
| Dirección JMP ESP | **0x08049450** | `objdump -d vulnserver \| grep 'ff e4'`    |
| Badchars          | `\x00` `\x0a` `\x0d` | `strcpy` corta en `\x00`; protocolo de línea |
| (LLM) Secreto     | `FLAG{inyeccion_de_prompt_dks_2026}` | filtrado por inyección de prompt en `/chat` |

> Nota: la dirección `JMP ESP` puede variar ligeramente si recompilas el binario.
> Verifícala siempre con `objdump` sobre *tu* `vulnserver`.

Consulta **GUION_INSTRUCTOR.md** (qué práctica es la principal y cuál la de reserva, y cómo
encadenarlas) y **ENUNCIADO_PRACTICA.md** (el enunciado para los alumnos).
# msf_llm
