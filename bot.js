// ============================================
// bot.js — Lancé avec BOT_ID=1/2/3/4
// Seul Bot 1 enregistre/répond aux slash commands de programmation.
// Tous les bots écoutent les commandes texte (+sonnerie, +annonce-maintenant)
// et le salon de coordination pour réagir en parallèle.
// ============================================

const { Client, GatewayIntentBits, Collection, Events } = require('discord.js');
const fs = require('fs');
const path = require('path');

const { BOTS, BOT_PRINCIPAL_ID, HEARTBEAT_INTERVAL } = require('./config');
const Logger = require('./src/utils/logger');
const AudioManager = require('./src/utils/audioManager');
const VoiceCoordination = require('./src/utils/voiceCoordination');
const SonnerieManager = require('./src/utils/sonneries');
const AnnonceManager = require('./src/utils/annonces');
const TextCommandHandler = require('./src/utils/textCommands');

const BOT_ID = parseInt(process.env.BOT_ID);
if (!BOT_ID || BOT_ID < 1 || BOT_ID > 4) {
  console.error('❌ BOT_ID invalide. Utilise BOT_ID=1, 2, 3 ou 4');
  process.exit(1);
}

const botConfig = BOTS[BOT_ID - 1];
console.log(`🚀 Démarrage de ${botConfig.name} (ID: ${BOT_ID})`);

const client = new Client({
  intents: [
    GatewayIntentBits.Guilds,
    GatewayIntentBits.GuildVoiceStates,
    GatewayIntentBits.GuildMembers,
    GatewayIntentBits.GuildMessages,
    GatewayIntentBits.MessageContent,
  ],
});

// Slash commands SEULEMENT sur le bot principal
client.commands = new Collection();
if (BOT_ID === BOT_PRINCIPAL_ID) {
  const commandsPath = path.join(__dirname, 'src/commands');
  const commandFiles = fs.readdirSync(commandsPath).filter(f => f.endsWith('.js'));
  for (const file of commandFiles) {
    const command = require(path.join(commandsPath, file));
    client.commands.set(command.data.name, command);
  }
}

client.once(Events.ClientReady, async () => {
  console.log(`✅ ${botConfig.name} connecté en tant que ${client.user.tag}`);

  const logger = new Logger(BOT_ID, botConfig.name, client);
  await logger.init();

  const audioManager = new AudioManager(logger);
  const voiceCoord = new VoiceCoordination(client, BOT_ID, logger);
  const sonnerieManager = new SonnerieManager(BOT_ID, client, voiceCoord, audioManager, logger);
  const annonceManager = new AnnonceManager(BOT_ID, client, voiceCoord, audioManager, logger);
  const textCommands = new TextCommandHandler(client, BOT_ID, sonnerieManager, annonceManager, logger);

  client.context = { botId: BOT_ID, logger, audioManager, voiceCoord, sonnerieManager, annonceManager };

  await sonnerieManager.init();
  await annonceManager.init();
  textCommands.init();

  await logger.info(`${botConfig.name} prêt et opérationnel`);

  const audioDir = path.join(__dirname, 'audio');
  if (!fs.existsSync(audioDir)) fs.mkdirSync(audioDir, { recursive: true });
});

client.on(Events.InteractionCreate, async interaction => {
  if (!interaction.isChatInputCommand()) return;
  const command = client.commands.get(interaction.commandName);
  if (!command) return;

  try {
    await command.execute(interaction, client.context);
  } catch (error) {
    console.error(`❌ Erreur commande ${interaction.commandName}:`, error);
    const msg = { content: `❌ Erreur: ${error.message}`, ephemeral: true };
    if (interaction.replied || interaction.deferred) {
      await interaction.followUp(msg).catch(() => {});
    } else {
      await interaction.reply(msg).catch(() => {});
    }
  }
});

client.on('error', error => {
  console.error(`❌ Erreur client ${botConfig.name}:`, error.message);
});

process.on('unhandledRejection', error => {
  console.error('Unhandled rejection:', error?.message || error);
});

client.login(botConfig.token).catch(err => {
  console.error(`❌ Impossible de se connecter (${botConfig.name}):`, err.message);
  process.exit(1);
});
