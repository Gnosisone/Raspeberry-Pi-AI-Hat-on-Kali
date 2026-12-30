#!/usr/bin/env bash
# =============================================================
# ask-llm-hailo.sh — interroge un modèle LLM sur la puce Hailo
# Version : 2.0 — testée le 2026-12-29 (apostrophes et accents : OK)
#
# ----- FRANÇAIS -----
# BUT        : poser une question à un modèle Hailo (via hailo-ollama)
#              et afficher seulement la réponse.
# CE QUE     : construit la requête JSON de façon SÛRE avec jq
#   ÇA FAIT    (échappe apostrophes, guillemets, accents, sauts de ligne),
#              l'envoie à l'API locale, puis lit la réponse.
# LANCER     : ./ask-llm-hailo.sh <modèle> "<question>"
#   exemple  : ./ask-llm-hailo.sh qwen2.5-instruct:1.5b "qu'est-ce qu'une poutre ?"
# DÉPENDANCE : jq — processeur JSON en ligne de commande (licence MIT)
#   Installer : sudo apt install jq   |   Officiel : https://jqlang.org
#
# ----- ENGLISH -----
# ask-llm-hailo.sh — query an LLM model on the Hailo chip
# Version: 2.0 — tested 2026-12-29 (apostrophes and accents: OK)
# PURPOSE    : ask a question to a Hailo model (via hailo-ollama)
#              and print only the answer.
# HOW        : safely builds the JSON request with jq
#              (escapes apostrophes, quotes, accents, newlines),
#              sends it to the local API, then reads the answer.
# RUN        : ./ask-llm-hailo.sh <model> "<question>"
#   example  : ./ask-llm-hailo.sh qwen2.5-instruct:1.5b "what is a beam?"
# DEPENDENCY : jq — command-line JSON processor (MIT license)
#   Install  : sudo apt install jq   |   Official: https://jqlang.org
#              (jq is in the official Debian/Kali/Raspberry Pi OS repo)
#
# -------------------------------------------------------------
# Auteur / Author : JF Raymond — jf-ia-lab.com — L'humain aux commandes
#                   Claude Opus 4.8 — partenaire de connaissance
#
# Fait dans le cadre de la distribution Kali + Hailo qui s'appuie sur le
# travail de Gnosisone (dépôt « Raspeberry-Pi-AI-Hat-on-Kali »).
# Built as part of the Kali + Hailo distribution, based on Gnosisone's
# work (repo "Raspeberry-Pi-AI-Hat-on-Kali"). Gnosisone keeps credit for the base.
# =============================================================

set -euo pipefail

# --- Vérifier les arguments / Check arguments (modèle + question) ---
if [ "$#" -ne 2 ]; then
  echo "Usage : $0 <modèle/model> \"<question>\"" >&2
  exit 1
fi

modele="$1"
question="$2"

# --- Construire le JSON de façon sûre / Safely build the JSON (jq escapes all) ---
corps=$(jq -n \
  --arg m "$modele" \
  --arg q "$question" \
  '{model: $m, messages: [{role: "user", content: $q}], stream: false}')

# --- Envoyer à l'API et lire la réponse / Send to the API and read the answer ---
curl --silent http://localhost:8000/api/chat \
  -H 'Content-Type: application/json' \
  -d "$corps" \
  | jq -r '.message.content'
