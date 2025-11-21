# 🚀 PulseCheck -- Setup Automatizado

Script PRO que configura toda a stack PulseCheck (FIAP GS2):

-   Backend (Java Spring Boot)
-   Banco MySQL com seed completo
-   Front-end mobile (React Native + Expo)
-   Docker silencioso
-   Header RGB animado
-   Spinner + barra de progresso
-   Flag `--reset` para limpeza segura

------------------------------------------------------------------------

## 📦 Pré-requisitos

-   Docker\
-   Docker Compose\
-   Node.js + npm\
-   Git\
-   Expo Go instalado no celular\
-   macOS ou Linux

------------------------------------------------------------------------

## ▶️ Como executar o script

1.  Dê permissão de execução:

``` bash
chmod +x setup-pulsecheck.sh
```

2.  Execute:

``` bash
./setup-pulsecheck.sh
```

------------------------------------------------------------------------

## 🔁 Reset completo do ambiente

Para limpar containers, imagens, volumes e rede **somente do
PulseCheck**:

``` bash
./setup-pulsecheck.sh --reset
```

Isso remove apenas:

-   `pulse_mysql`
-   `pulse_api`
-   Volume `pulsecheck-stack_db-data`
-   Rede `pulsecheck-stack_default`
-   Imagem `fiap-gs2`

E então continua o setup automaticamente.

------------------------------------------------------------------------

## 📱 Usando o Expo Go

No final, o script pergunta:

    Deseja iniciar o front-end (Expo)? (s/n):

Se "s", ele:

-   Instala dependências (se necessário)
-   Abre o Expo CLI
-   Mostra QR Code no terminal

📌 Celular deve estar **na mesma rede Wi-Fi** que o computador.

------------------------------------------------------------------------

## 🐳 Serviços disponíveis

### API Backend:

    http://SEU-IP:8080

### MySQL:

    host: localhost
    port: 3307
    database: pulsecheck
    user: root
    password: root

------------------------------------------------------------------------

## 🎨 Recursos do Script

  Recurso              Descrição
  -------------------- ---------------------------------------
  RGB Header           Animação Matrix de 6 segundos
  Barra de progresso   6 etapas principais
  Spinner animado      Durante tarefas longas
  Reset seguro         Apenas recursos PulseCheck
  Docker silencioso    Sem logs poluídos
  Auto .env            IP local configurado automaticamente
  Clone silencioso     Git sem ruído
  Setup full           Ambiente completo em um único comando

------------------------------------------------------------------------

## 🎉 Obrigado por usar o Setup PulseCheck!

Se quiser expandir para: - versão instalável `.pkg` - interface TUI com
menus - logs avançados - monitoramento da stack

... é só pedir! 😎
