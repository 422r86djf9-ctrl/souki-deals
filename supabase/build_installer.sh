#!/usr/bin/env bash
# Assemble les migrations en un seul fichier à coller dans Supabase > SQL Editor.
# La première ligne est « begin; » (pas de commentaire en tête : certains copier-coller l'abîment).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
{
  echo "begin;"
  echo "-- SOUKI DEALS : installateur complet, a coller dans Supabase > SQL Editor > Run."
  for f in "$HERE"/migrations/*.sql; do echo; echo "-- >>> $(basename "$f")"; cat "$f"; done
  echo
  echo "commit;"
} > "$HERE/INSTALLER_SOUKI_DEALS.sql"

# Mise à jour des bases déjà installées (n'efface rien, relançable)
{
  echo "begin;"
  echo "-- SOUKI DEALS : mise a jour 005 (factures des commissions). N'efface rien, relancable."
  cat "$HERE/migrations/005_factures.sql"
  echo
  echo "commit;"
} > "$HERE/MISE_A_JOUR_005_FACTURES.sql"

{
  echo "begin;"
  echo "-- SOUKI DEALS : mise a jour 006 (conditions acceptees, releve annuel). N'efface rien, relancable."
  cat "$HERE/migrations/006_releve.sql"
  echo
  echo "commit;"
} > "$HERE/MISE_A_JOUR_006_RELEVE.sql"

{
  echo "begin;"
  echo "-- SOUKI DEALS : mise a jour 007 (scan inverse : QR code du magasin). N'efface rien, relancable."
  cat "$HERE/migrations/007_scan_inverse.sql"
  echo
  echo "commit;"
} > "$HERE/MISE_A_JOUR_007_SCAN.sql"

{
  echo "begin;"
  echo "-- SOUKI DEALS : mise a jour 008 (nombre d'inscrits). N'efface rien, relancable."
  cat "$HERE/migrations/008_inscrits.sql"
  echo
  echo "commit;"
} > "$HERE/MISE_A_JOUR_008_INSCRITS.sql"

{
  echo "begin;"
  echo "-- SOUKI DEALS : mise a jour 009 (offre de bienvenue, promos des commercants). N'efface rien, relancable."
  cat "$HERE/migrations/009_promos.sql"
  echo
  echo "commit;"
} > "$HERE/MISE_A_JOUR_009_PROMOS.sql"

{
  echo "begin;"
  echo "-- SOUKI DEALS : mise a jour 010 (IBAN des commercants). N'efface rien, relancable."
  cat "$HERE/migrations/010_iban.sql"
  echo
  echo "commit;"
} > "$HERE/MISE_A_JOUR_010_IBAN.sql"

{
  echo "begin;"
  echo "-- SOUKI DEALS : mise a jour 011 (suppression du compte, notifications). N'efface rien, relancable."
  cat "$HERE/migrations/011_compte_notifications.sql"
  echo
  echo "commit;"
} > "$HERE/MISE_A_JOUR_011_COMPTE_NOTIFS.sql"

{
  echo "begin;"
  echo "-- SOUKI DEALS : mise a jour 012 (photos des produits). N'efface rien, relancable."
  cat "$HERE/migrations/012_photos.sql"
  echo
  echo "commit;"
} > "$HERE/MISE_A_JOUR_012_PHOTOS.sql"

{
  echo "begin;"
  echo "-- SOUKI DEALS : mise a jour 013 (notifications completes). N'efface rien, relancable."
  cat "$HERE/migrations/013_notifications_completes.sql"
  echo
  echo "commit;"
} > "$HERE/MISE_A_JOUR_013_NOTIFICATIONS.sql"

{
  echo "begin;"
  echo "-- SOUKI DEALS : mise a jour 014 (e-mails d'inscription envoyes par Resend). N'efface rien, relancable."
  cat "$HERE/migrations/014_emails.sql"
  echo
  echo "commit;"
} > "$HERE/MISE_A_JOUR_014_EMAILS.sql"

{
  echo "begin;"
  echo "-- SOUKI DEALS : mise a jour 015 (bienvenue limitee aux 1000 premiers clients). Relancable."
  cat "$HERE/migrations/015_bienvenue_1000.sql"
  echo
  echo "commit;"
} > "$HERE/MISE_A_JOUR_015_BIENVENUE_1000.sql"

{
  echo "begin;"
  echo "-- SOUKI DEALS : mise a jour 016 (bon de l'offre choisie). Relancable."
  cat "$HERE/migrations/016_bon_offre.sql"
  echo
  echo "commit;"
} > "$HERE/MISE_A_JOUR_016_BON_OFFRE.sql"

{
  echo "begin;"
  echo "-- SOUKI DEALS : mise a jour 017 (derniers inscrits, resume quotidien). Relancable."
  cat "$HERE/migrations/017_inscrits_detail.sql"
  echo
  echo "commit;"
} > "$HERE/MISE_A_JOUR_017_INSCRITS.sql"

{
  echo "begin;"
  echo "-- SOUKI DEALS : mise a jour 018 (messagerie avec le fondateur). Relancable."
  cat "$HERE/migrations/018_messagerie.sql"
  echo
  echo "commit;"
} > "$HERE/MISE_A_JOUR_018_MESSAGERIE.sql"

{
  echo "begin;"
  echo "-- SOUKI DEALS : mise a jour 019 (boutique d'essai pour le fondateur). Relancable."
  cat "$HERE/extras/019_boutique_essai.sql"
  echo
  echo "commit;"
} > "$HERE/MISE_A_JOUR_019_BOUTIQUE_ESSAI.sql"

{
  echo "begin;"
  echo "-- SOUKI DEALS : mise a jour 020 (visite d'essai du fondateur). Relancable."
  cat "$HERE/migrations/020_visite_essai.sql"
  echo
  echo "commit;"
} > "$HERE/MISE_A_JOUR_020_VISITE_ESSAI.sql"

{
  echo "begin;"
  echo "-- SOUKI DEALS : mise a jour 021 (compte de la boutique d'essai)."
  echo "-- AVANT DE LANCER : remplacez ChoisissezUnMotDePasse (plus bas) par le mot de passe de votre choix."
  cat "$HERE/migrations/021_boutique_essai_active.sql"
  echo
  cat "$HERE/extras/021_compte_boutique_essai.sql"
  echo
  echo "commit;"
} > "$HERE/MISE_A_JOUR_021_COMPTE_ESSAI.sql"

{
  echo "begin;"
  cat "$HERE/migrations/021_boutique_essai_active.sql"
  echo
  echo "commit;"
} > "$HERE/MISE_A_JOUR_021_BOUTIQUE_ACTIVE.sql"

{
  echo "begin;"
  echo "-- SOUKI DEALS : mise a jour 022 (precommande et arrivee detectee). Relancable."
  cat "$HERE/migrations/022_precommande.sql"
  echo
  echo "commit;"
} > "$HERE/MISE_A_JOUR_022_PRECOMMANDE.sql"

{
  echo "begin;"
  echo "-- SOUKI DEALS : mise a jour 023 (placer la boutique d'essai). Relancable."
  cat "$HERE/migrations/023_placer_boutique_essai.sql"
  echo
  echo "commit;"
} > "$HERE/MISE_A_JOUR_023_PLACER_ESSAI.sql"

{
  echo "begin;"
  echo "-- SOUKI DEALS : mise a jour 024 (caissiers : plusieurs caisses par commerce). Relancable."
  cat "$HERE/migrations/024_caissiers.sql"
  echo
  echo "commit;"
} > "$HERE/MISE_A_JOUR_024_CAISSIERS.sql"

{
  echo "begin;"
  echo "-- SOUKI DEALS : mise a jour 025 (video du commerce, 10 secondes). Relancable."
  cat "$HERE/migrations/025_clips.sql"
  echo
  echo "commit;"
} > "$HERE/MISE_A_JOUR_025_VIDEO.sql"
