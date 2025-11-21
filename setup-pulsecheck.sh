#!/usr/bin/env bash
set -euo pipefail

RESET="\033[0m"
BOLD="\033[1m"

RED="\033[31m"
GREEN="\033[32m"
YELLOW="\033[33m"
BLUE="\033[34m"
MAGENTA="\033[35m"
CYAN="\033[36m"

LIGHT_GREEN="\033[92m"
LIGHT_BLUE="\033[94m"
LIGHT_CYAN="\033[96m"
LIGHT_MAGENTA="\033[95m"

spinner() {
    local pid=$!
    local delay=0.1
    local spin='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'

    while kill -0 "$pid" 2>/dev/null; do
        for i in $(seq 0 9); do
            printf "\r${CYAN}${spin:i:1}${RESET}"
            sleep $delay
        done
    done
    printf "\r"
}

TOTAL_STEPS=6
CURRENT_STEP=0

update_progress() {
    local msg="$1"
    CURRENT_STEP=$((CURRENT_STEP + 1))
    local percent=$((CURRENT_STEP * 100 / TOTAL_STEPS))
    local filled=$((percent / 4)) # 25 blocos
    local bar=""

    for i in $(seq 1 25); do
        if [ "$i" -le "$filled" ]; then bar="${bar}█"
        else bar="${bar}░"
        fi
    done

    printf "\r${LIGHT_MAGENTA}[%-25s] %3d%%${RESET} - %s" \
        "$bar" "$percent" "$msg"

    if [ "$CURRENT_STEP" -eq "$TOTAL_STEPS" ]; then echo ""; fi
}

log() { echo -e "${LIGHT_BLUE}${1}${RESET}"; }
success() { echo -e "${GREEN}✔ ${1}${RESET}"; }
warn() { echo -e "${YELLOW}⚠ ${1}${RESET}"; }
info() { echo -e "${CYAN}${1}${RESET}"; }

clear

HEADER="
========================================
              PULSECHECK
        Setup Automatizado (FIAP)
========================================
"

echo -e "${MAGENTA}${BOLD}${HEADER}${RESET}"

COLORS=(
    "\033[31m" "\033[32m" "\033[33m"
    "\033[34m" "\033[35m" "\033[36m"
    "\033[95m" "\033[96m"
)

DURATION=6
INTERVAL=0.15
CYCLES=$(echo "$DURATION / $INTERVAL" | bc)

for i in $(seq 1 $CYCLES); do
    COLOR=${COLORS[$((RANDOM % ${#COLORS[@]}))]}
    printf "\r${COLOR}${HEADER}${RESET}"
    sleep $INTERVAL
done

sleep 0.2
clear

echo -e "${LIGHT_CYAN}${BOLD}${HEADER}${RESET}"
echo ""
echo -e "${LIGHT_CYAN}🚀 Setup automatizado iniciado!${RESET}"
echo ""

STACK_DIR="pulsecheck-stack"
BACKEND_REPO="https://github.com/bruperdd/fiap-gs2.git"
FRONTEND_REPO="https://github.com/bfukumori/pulse-check-app.git"

reset_pulsecheck() {
    echo -e "${YELLOW}⚠ Reset solicitado — limpando recursos PulseCheck...${RESET}"

    docker rm -f pulse_mysql pulse_api &>/dev/null || true
    docker volume rm ${STACK_DIR}_db-data &>/dev/null || true
    docker rmi -f $(docker images --format '{{.Repository}}' | grep -i 'fiap-gs2') &>/dev/null || true
    docker network rm ${STACK_DIR}_default &>/dev/null || true

    success "Reset concluído!"
    echo ""
}

if [[ "${1:-}" == "--reset" ]]; then
    reset_pulsecheck
fi

run_compose_silent() {
    if docker compose version &>/dev/null; then
        docker compose "$@" &>/dev/null
    else
        docker-compose "$@" &>/dev/null
    fi
}

log "Criando pasta principal..."
mkdir -p "$STACK_DIR"
cd "$STACK_DIR"
success "Pasta criada!"
update_progress "Estrutura criada"

clone_repo() {
    local repo=$1
    local folder=$2

    if [ ! -d "$folder" ]; then
        info "Clonando ${folder}..."
        (git clone "$repo" "$folder" &>/dev/null) &
        spinner
        success "${folder} clonado!"
    else
        warn "${folder} já existe — pulando clone."
    fi
}

clone_repo "$BACKEND_REPO" "fiap-gs2"
clone_repo "$FRONTEND_REPO" "pulse-check-app"
update_progress "Repositórios clonados"

mkdir -p db
cat > db/init.sql << 'EOF'
-- (SEED COMPLETO COMO ENVIADO ANTES)
DROP DATABASE IF EXISTS pulsecheck;
CREATE DATABASE pulsecheck;
USE pulsecheck;

CREATE TABLE departments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    department_id INT,
    email VARCHAR(255) NOT NULL UNIQUE,
    name VARCHAR(255) NOT NULL,
    role ENUM('member','admin') DEFAULT 'member',
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    active TINYINT(1) DEFAULT 1,
    FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE SET NULL
);

CREATE TABLE checkins (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    mood INT NOT NULL CHECK (mood BETWEEN 1 AND 5),
    note TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE suggestions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    mood_target INT CHECK (mood_target BETWEEN 1 AND 5)
);

INSERT INTO departments (name) VALUES
('Recursos Humanos'),('Tecnologia da Informação'),
('Financeiro'),('Marketing'),('Vendas');

INSERT INTO users (department_id, email, name, role, password_hash) VALUES
(1,'admin@pulsecheck.com','Administrador','admin',
'$2a$10$S409pHNbCrUS9T5bwggjR.7EWVGZbAGR/DcyByX23VyIgzbBEQFgS');

INSERT INTO checkins (user_id, mood, note) VALUES
(1,5,'Excelente dia!'),(1,4,'Bom progresso'),
(1,3,'Dia ok'),(1,1,'Dia difícil'),(1,4,'Feedback positivo');

INSERT INTO suggestions (title, description, mood_target) VALUES
('Check-in Individual','Conversa imediata com RH',1),
('Apoio Psicológico','Atendimento emergencial',1),
('Dia de Pausa','Descanso planejado',1),
('Redução de Carga','Reduzir tarefas',1),
('Pausa Respiração','5 minutos a cada 60',2),
('Meditação Mensal','Sessões mensais',3),
('Canal Anônimo','Canal de apoio',1),
('Reconhecimento Semanal','Destacar resultados',4),
('Integração','Melhorar comunicação',4),
('Feedback 1:1','Sessões quinzenais',3),
('Blocos de Foco','Pomodoro',3),
('Redução de Reuniões','Eliminar as inúteis',2),
('Treinamento Produtividade','Cursos internos',3),
('Alongamentos','2x ao dia',4),
('Caminhada','Grupo semanal',5),
('Espaço Relax','Sala de descanso',2),
('Clube do Livro','Cultura interna',4);
EOF

success "Seed criado!"
update_progress "Seed configurado"

cat > fiap-gs2/Dockerfile << 'EOF'
FROM maven:3.9-eclipse-temurin-21 AS app
WORKDIR /app
COPY pom.xml .
COPY src ./src
RUN mvn -q -DskipTests package
EXPOSE 8080
CMD ["mvn", "spring-boot:run"]
EOF

success "Dockerfile criado!"

cat > docker-compose.yml << 'EOF'
version: "3.9"

services:
  mysql:
    image: mysql:8.0
    container_name: pulse_mysql
    restart: unless-stopped
    environment:
      MYSQL_ROOT_PASSWORD: root
      MYSQL_DATABASE: pulsecheck
    ports:
      - "3307:3306"
    volumes:
      - db-data:/var/lib/mysql
      - ./db/init.sql:/docker-entrypoint-initdb.d/init.sql:ro

  api:
    build:
      context: ./fiap-gs2
      dockerfile: Dockerfile
    container_name: pulse_api
    restart: unless-stopped
    depends_on:
      - mysql
    environment:
      SPRING_DATASOURCE_URL: jdbc:mysql://mysql:3306/pulsecheck
      SPRING_DATASOURCE_USERNAME: root
      SPRING_DATASOURCE_PASSWORD: root
    ports:
      - "8080:8080"

volumes:
  db-data:
EOF

success "docker-compose.yml criado!"
update_progress "Docker configurado"

HOST_IP=$(ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1 2>/dev/null || echo "127.0.0.1")
echo "EXPO_PUBLIC_API_BASE_URL=\"http://${HOST_IP}:8080\"" > pulse-check-app/.env.development

success ".env configurado"
update_progress "Env aplicado"

info "Subindo containers silenciosamente..."
(run_compose_silent up -d --build) &
spinner
success "Infraestrutura ativa!"
update_progress "Containers rodando"

echo ""
info "API:    ${LIGHT_GREEN}http://${HOST_IP}:8080${RESET}"
info "MySQL:  ${LIGHT_GREEN}localhost:3307${RESET}"
echo ""

read -p "$(echo -e ${YELLOW}'Deseja iniciar o front-end (Expo)? (s/n): '${RESET})" START_EXPO

if [[ "$START_EXPO" =~ ^[sS]$ ]]; then
    cd pulse-check-app

    if [ ! -d "node_modules" ]; then
        warn "Instalando dependências..."
        (npm install &>/dev/null) &
        spinner
        success "Dependências instaladas!"
    fi

    npx expo start
else
    success "Setup finalizado!"
    echo -e "${LIGHT_CYAN}Para rodar o front-end depois:${RESET}"
    echo -e "${LIGHT_GREEN}cd ${STACK_DIR}/pulse-check-app && npx expo start${RESET}"
fi

echo ""
success "🎉 Ambiente PulseCheck configurado com sucesso!"
echo -e "${LIGHT_CYAN}Certifique-se que o celular está na mesma rede Wi-Fi.${RESET}"
