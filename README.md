# 📅 AgendaCli

> Gestão offline de clientes, serviços, agendamentos, cobranças e saldos para profissionais autônomos — construído com **Flutter**.

![Status do Projeto](https://img.shields.io/badge/status-em%20desenvolvimento-blue)
![Plataforma](https://img.shields.io/badge/plataforma-Flutter%20(Offline)-02569B?logo=flutter&logoColor=white)
![Tema](https://img.shields.io/badge/tema-Claro%20%7C%20Escuro-lightgrey)

---

## 💡 Sobre o Projeto

O **AgendaCli** foi criado para facilitar o dia a dia de **profissionais autônomos** que precisam de agilidade e autonomia sem depender de conexão com a internet. Com ele, você centraliza pedidos de serviços, acompanha pagamentos realizados pelos clientes e visualiza o desempenho financeiro em gráficos claros.

---

## ✨ Funcionalidades Principais

* **Agenda e Pedidos de Serviços:** Marque e acompanhe agendamentos de clientes em um calendário mensal interativo com marcações visuais por dia.
* **Saldos (Lucros e Prejuízos):** Visualize a evolução financeira, incluindo gráficos de **Lucros**, para acompanhar ganhos e impactos no resultado.
* **Cobranças e Pagamentos:** Controle os pagamentos realizados pelos clientes vinculados aos serviços prestados.
* **100% Offline:** Funciona localmente no dispositivo para que você trabalhe em qualquer lugar, mesmo sem internet.
* **Temas Claro e Escuro:** Alternância de aparência na tela de **Configurações** para maior conforto visual em qualquer horário.
* **Perfil e Configurações:** Gerencie informações básicas (como nome e e-mail) e ajustes do aplicativo, incluindo opção de **Segurança**.

## 🛠️ Tecnologias e Bibliotecas

* **[Flutter](https://flutter.dev/)** — Framework UI multiplataforma.
* **[table_calendar](https://pub.dev/packages/table_calendar)** — Calendário interativo para visualização e marcação de agendamentos.
* **[fl_charts](https://pub.dev/packages/fl_charts)** — Gráficos para acompanhamento de métricas como lucros e saldos.
* **[shared_preferences](https://pub.dev/packages/shared_preferences)** — Armazenamento local simples de preferências, como o tema do aplicativo e configurações.

```
AgendaCli/
├── lib/
│   ├── main.dart
│   ├── pages/        # Telas (agenda, financeiro/gráficos, configurações...)
│   ├── ajudantes/        # Componentes reutilizáveis
|   ├── controle/        # Arquivos de controle de dados
│   └── models/         # Modelos de dados (clientes, serviços, cobranças, saldos)
├── pubspec.yaml
└── README.md
