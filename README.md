# CRM - Gestor de Candidaturas (JobTracker)

Plataforma completa para gestão, acompanhamento e automação do ciclo de vida de candidaturas a emprego, desenhada sob uma **Arquitetura Baseada em Eventos (EDA - Event-Driven Architecture)**.

---

## 🏛️ Arquitetura do Sistema

O sistema é composto por múltiplos serviços desacoplados e orquestrados via Docker:

```text
┌─────────────────────────┐          ┌─────────────────────────┐
│     CRM MVC (.NET)      │          │       PostgreSQL        │
│  (Interface & Registo)  │          │   (jobtracker_db:5432)  │
└────────────┬────────────┘          └────────────▲────────────┘
             │                                    │
             │ (publica application_created)      │ (queries Dapper / EF Core)
             ▼                                    │
┌─────────────────────────┐          ┌────────────┴────────────┐
│   RabbitMQ (Broker)     │─────────►│  JobNotificationWorker │
│      (Porta 5672)       │ (consome)│    (Worker Service)     │
└─────────────────────────┘          └────────────┬────────────┘
                                                  │
                                                  │ (dispara alertas SMTP)
                                                  ▼
                                     ┌─────────────────────────┐
                                     │   Mailtrap.io (SMTP)    │
                                     └─────────────────────────┘
```

1. **CRM MVC**: Aplicação web com ASP.NET Core MVC onde o utilizador gere empresas e candidaturas. Ao criar uma nova candidatura, publica assincronamente um evento JSON na fila do RabbitMQ.
2. **RabbitMQ**: Message broker responsável pelo desacoplamento e fiabilidade na entrega de mensagens entre o MVC e serviços em background.
3. **JobNotificationWorker**: Background Service (.NET Generic Host) autónomo:
   * **Consumidor em Tempo Real**: Escuta eventos `application_created` no RabbitMQ.
   * **Cronjob Automatizado (PeriodicTimer)**: Corre diariamente uma rotina de verificação no PostgreSQL usando **Dapper** para identificar candidaturas esquecidas (sem resposta há mais de 14 dias).
   * **Serviço de Email (SMTP)**: Dispara notificações HTML personalizadas via **Mailtrap** alertando para follow-up de vagas antigas.
4. **PostgreSQL**: Base de dados relacional que persiste entidades de domínio e autenticação de utilizadores.

---

## 🛠️ Stack Tecnológica

* **Backend:** C# / .NET 10.0 (ASP.NET Core MVC & Worker Services)
* **Message Broker:** RabbitMQ 3 (AMQP Protocol & Management Dashboard)
* **Acesso a Dados:** Entity Framework Core (ORM) + Dapper (Micro-ORM para queries de alta performance)
* **Base de Dados:** PostgreSQL 18
* **Autenticação:** ASP.NET Core Identity
* **Email & Notificações:** SMTP transacional integrado com Mailtrap.io
* **DevOps & Containers:** Docker (Multi-stage builds) & Docker Compose (com Healthchecks)

---

## 🚀 Como Executar com Docker Compose

Graças à orquestração multi-contentor, todo o ambiente sobe com um único comando:

1. Clona o repositório:
   ```bash
   git clone https://github.com/Telmo47/CRM.git
   cd CRM
   ```

2. Arranca todos os 4 serviços:
   ```bash
   docker compose up --build
   ```

3. Acessos:
   * **Aplicação Web (MVC):** [http://localhost:5055](http://localhost:5055)
   * **Painel RabbitMQ:** [http://localhost:15672](http://localhost:15672) (User: `guest` / Pass: `guest`)
   * **PostgreSQL:** `localhost:5432` (User: `postgres` / DB: `jobtracker_db`)

---

## 📸 Screenshots

### Dashboard
![Dashboard com métricas e navegação principal](docs/images/dashboard.png)

### Lista de Candidaturas
![Tabela de candidaturas com filtros de pesquisa](docs/images/candidaturas.png)
