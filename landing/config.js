// Configuração do escritório para a landing page (Opção 1 da issue #15).
// Troque os valores de exemplo pelos dados reais do escritório ao publicar.
// Nenhum dado real nem segredo deve ser enviado para o repositório.
window.RITO_LANDING = {
  escritorio: 'Seu Escritório',
  oab: 'OAB/UF 000.000',
  cidade: 'Sua Cidade - UF',
  desde: '2010',
  atendimento: 'presencial e online',
  whatsapp: '5500000000000',
  telefoneExibicao: '(00) 00000-0000',
  telefoneLink: '+5500000000000',
  email: 'contato@seuescritorio.adv.br',
  enderecoLinha1: 'Rua Exemplo, 100, Centro',
  enderecoLinha2: 'Sua Cidade - UF',
  horarioLinha1: 'Segunda a sexta',
  horarioLinha2: '9h às 18h',
  // Endereço da API do Rito e ID numérico do escritório (conta_id em GET /api/eu).
  // Em produção, inclua o domínio desta landing em CORS_ORIGENS no .env da API.
  apiUrl: location.origin, // mesmo endereço do site: a Vercel repassa /api para a API
  contaId: 1, // Guimarães Silva Advogados
};
