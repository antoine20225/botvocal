# Discord Bots v2 — Coordination via salon Discord

## Architecture

- **Bot 1 uniquement** a les slash commands `/sonnerie` (programmation : set, list, delete, pause, volume, annonce-programmer, verrouillage...)
- **Tous les bots** écoutent les commandes texte `+` (admins seulement) :
  - `+sonnerie nom_du_fichier.mp3` → déclenche une sonnerie immédiate
  - `+annonce-maintenant Votre texte` → déclenche une annonce TTS immédiate
- La coordination entre bots passe par le **salon Discord** `1521468597602353152` : 
  quand un bot reçoit une commande +, il poste un signal JSON dans ce salon.
  Tous les bots (lui inclus) le lisent instantanément et chacun va chercher
  un salon vocal peuplé **non occupé par un autre bot** (vérifié nativement
  via `channel.members`, sans base de données ni fichier).

## Installation

```bash
npm install
node src/deploy-commands.js
```

Puis double-clique sur `start-bots.bat` pour lancer les 4 bots.

## Utilisation

- `/sonnerie set heure:08:00 fichier:matin.mp3` (sur le Bot 1 uniquement)
- `+sonnerie matin.mp3` (tape ça dans n'importe quel salon, n'importe quel bot le voit)
- `+annonce-maintenant Réunion dans 5 minutes`

## Important

- Place tes fichiers audio dans le dossier `audio/`
- Le salon `1521468597602353152` doit être visible par les 4 bots (permissions: Voir le salon, Envoyer des messages, Lire l'historique)
- Garde ce salon dédié à la coordination — n'y mets pas de discussion humaine, ou désactive les notifications pour ne pas être pollué par les messages `##SIGNAL##`
