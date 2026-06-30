module.exports = {
  SUPABASE_URL: 'https://dkiqjhvfzbqulszeisyk.supabase.co',
  SUPABASE_ANON_KEY: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRraXFqaHZmemJxdWxzemVpc3lrIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODI3NTEwNDIsImV4cCI6MjA5ODMyNzA0Mn0.jxVbC85_Kc1xSawjUpK78_7hMD7ytZkJS82xIoVUQtY',

  GUILD_ID: '1492463423542399066',
  CATEGORIE_ID: '1519474984047607810',
  COORDINATION_CHANNEL_ID: '1521468597602353152',
  TIMEZONE: 'Europe/Paris',

  // Préfixe pour les commandes texte (+sonnerie, +annonce-maintenant)
  PREFIX: '+',

  // Seul ce bot (ID 1) garde les slash commands de programmation (/sonnerie set, etc.)
  BOT_PRINCIPAL_ID: 1,

  BOTS: [
    { id: 1, name: 'SonBot-1', token: 'MTUyMTIzNTY5Nzc3MDQzMDUzNA.G3RQ33.X-CKBvMrcIvqi3QGdOPZy_vfAoJj9WqkNkL-Tc' },
    { id: 2, name: 'SonBot-2', token: 'MTUyMTIzNjY4MjkxMjA0MzI2OQ.GrnwZK.k-cUhooqrf1jMVwmYUcQ7aeWwuFyrtY0aVTlS0' },
    { id: 3, name: 'SonBot-3', token: 'MTUyMTIzNzA4NjI4NjM4MTExOA.Gd1x44.jfpy993vnryvmf-q0xkUAnIiH6PRiR52KXj89Y' },
    { id: 4, name: 'SonBot-4', token: 'MTUyMTIzNzcxNDA3NzQ4NzMxNA.GEtZsK.6qrqgb7e8LzzuIqWRR8SG7QLWDWdO57t8AT8k0' },
  ],

  VERROU_DELAI: 5,
  HEARTBEAT_INTERVAL: 30,
  AUDIO_DIR: './audio',
};
