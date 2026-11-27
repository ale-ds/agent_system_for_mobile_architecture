# Documento de Especificação de Produto (PRD)
**Produto:** PurrVax (Nome Provisório) — Gestão e Controle Vacinal para Felinos  
**Plataforma:** iOS Nativo (iPhone / iPad / Apple Watch companion)  
**Autor:** Arquiteto de Produto & PM Sênior  
**Versão:** 1.0 (MVP)

---

## 1. Visão Geral do Produto

### 1.1. Proposta de Valor
O **PurrVax** é um aplicativo iOS nativo desenvolvido especificamente para tutores e protetores de gatos organizarem a vida sanitária de seus felinos. O aplicativo simplifica o acompanhamento de esquemas vacinais (V3, V4, V5, Raiva, FeLV), desverminações e antipulgas, oferecendo alertas inteligentes, suporte a múltiplos perfis de gatos, sincronização via iCloud e exportação rápida de relatórios para veterinários ou hotéis felinos.

### 1.2. Visão Técnica iOS Nativa
Para garantir máxima performance, privacidade e integração com o ecossistema Apple, o produto adotará:
* **Interface:** SwiftUI (adotando os padrões do *Apple Human Interface Guidelines*).
* **Persistência de Dados:** SwiftData (Local-First com sincronização transparente via CloudKit).
* **Alertas:** `UserNotifications` (Notificações Locais avançadas e personalizáveis).
* **Engajamento:** Widgets nativos (`WidgetKit`) na tela inicial e de bloqueio.

---

## 2. Público-Alvo e Personas

### 2.1. Personas Principais
1. **Tutor Multi-cat ("Mãe/Pai de Gatos"):**
   * *Perfil:* Possui 3 ou mais gatos em casa.
   * *Dor:* Dificuldade em lembrar qual gato tomou qual vacina e quando vence a dose de reforço ou o vermífugo. Perde carteirinhas de papel com frequência.
   * *Necessidade:* Alternar rapidamente entre perfis, histórico unificado e alertas precisos.

2. **Adotante / Tutor Recém-chegado:**
   * *Perfil:* Adotou o primeiro filhote de gato recentemente.
   * *Dor:* Não conhece a periodicidade correta dos protocolos vacinais felinos (ex: reforço de V4/V5, teste de FeLV).
   * *Necessidade:* Sugestões de calendários vacinais pré-configurados e guias educativos dentro da UX.

---

## 3. Análise de Concorrentes e Diferenciais

Com base nas pesquisas de mercado (*PetDesk*, *Pet Health Tracker*, *DogCat App*):

| Concorrente | Pontos Fortes | Pontos Fracos | Oportunidade para o PurrVax |
| :--- | :--- | :--- | :--- |
| **PetDesk** | Muito completo, integração com clínicas. | Complexo, focado no mercado dos EUA, requer login/conta corporativa. | Experiência **offline-first**, sem necessidade de conta/login para começar. |
| **Pet Health Tracker** | Privado, simples de usar. | Interface genérica (cães/gatos), sem personalização felina específica. | **Foco 100% em Felinos**: Protocolos específicos (FeLV, V3/V4/V5), design adaptado ao universo felino. |
| **DogCat App** | Boa variedade de registros. | Excesso de funcionalidades (diário de xixi/cocô), poluindo a UX de vacinas. | **Foco e Simplicidade**: MVP focado em vacinas/imunizações com excelente UX e Widgets iOS. |

### 3.1. Diferenciais Competitivos do PurrVax
* **Especializado em Felinos:** Protocolos de vacinas com nomes e intervalos reais felinos pré-cadastrados.
* **Privacidade Absoluta (Local-First):** Dados salvos no dispositivo do usuário e no iCloud pessoal, sem necessidade de servidores de terceiros ou formulários extensos de cadastro.
* **Ecossistema Apple:** Suporte a Lock Screen Widgets, Dynamic Island (reforço do dia) e suporte ao iPadOS/WatchOS na roadmap.

---

## 4. Escopo do MVP (Minimum Viable Product)

### Épico 1: Gestão de Múltiplos Perfis (Multi-Pet)
* **RF01 - Cadastro do Gato:**
  * Nome, foto de perfil, data de nascimento/idade estimada, sexo, raça (com opção "SRD"), cor/pelagem, número do microchip e status de castração.
  * Informação sobre teste de FIV/FeLV (Negativo / Positivo / Não testado).
* **RF02 - Alternância de Perfis (Profile Switcher):**
  * Carrossel de fácil acesso ou menu dropdown nativo para trocar o gato ativo em 1 toque.
* **RF03 - Dashboard do Gato:**
  * Resumo do status vacinal (Em dia / Próxima vacina em X dias / Atrasada).

### Épico 2: Catálogo e Registro de Vacinas
* **RF04 - Catálogo Pré-definido de Vacinas Felinas:**
  * Lista padrão editável contendo:
    * **V3 (Tríplice Felina):** Panleucopenia, Calicivirose, Rinotraqueíte.
    * **V4 (Quadrupla Felina):** V3 + Clamidiose.
    * **V5 (Quíntupla Felina):** V4 + FeLV.
    * **Antirrábica.**
    * **Vacina contra FeLV (Dose única/reforço).**
* **RF05 - Registro de Aplicação:**
  * Nome da vacina, data de aplicação, data prevista para reforço, lote, marca/laboratório, nome do veterinário/clínica e foto do rótulo/frasco.
* **RF06 - Histórico Completo:**
  * Timeline cronológica contendo vacinas aplicadas e futuras vacinas.

### Épico 3: Sistema de Alertas e Notificações
* **RF07 - Configuração de Lembretes:**
  * Lembretes configuráveis para a data do reforço (ex: 30 dias antes, 7 dias antes, 1 dia antes e no dia).
  * Horário personalizado para a notificação aparecer.
* **RF08 - Notificações Locais Rich Notifications:**
  * Notificações nativas com ação direta (ex: "Marcar como Aplicada" ou "Adiar 1 dia").
* **RF09 - Widget iOS (Home & Lock Screen):**
  * Widget pequeno/médio exibindo a próxima vacina agendada dos gatos.

### Épico 4: Exportação e Compartilhamento
* **RF10 - Exportação em PDF (Carteira de Vacinação Digital):**
  * Gerador de documento PDF formatado com foto do gato, dados cadastrais e tabela de vacinas aplicadas/pendentes para envio por WhatsApp ou e-mail ao veterinário ou hotelzinho.

---

## 5. Requisitos Não-Funcionais (RNF)

### 5.1. Arquitetura e Tecnologia iOS
* **Plataforma Mínima:** iOS 17.0+ (utilizando recursos modernos de SwiftUI e SwiftData).
* **Persistência & Sync:** SwiftData integrado nativamente ao iCloud (CloudKit Sync). O usuário não precisa criar conta com senha.
* **Arquitetura de Código:** MVVM (Model-View-ViewModel) modularizada.

### 5.2. Desempenho e Armazenamento
* **Inicialização (Cold Start):** O app deve abrir em menos de 1.5 segundos em dispositivos iPhone 12 ou superior.
* **Armazenamento de Imagens:** Fotos dos perfis e dos frascos de vacina devem ser comprimidas localmente em formato HEIC/JPEG para economizar espaço em disco.

### 5.3. Usabilidade e Interface (HIG)
* **Suporte a Dark Mode / Light Mode:** Transição dinâmica e nativa de temas.
* **Dynamic Type:** Adaptação completa de textos para acessibilidade (tamanhos grandes de fonte).
* **Feedback Háptico:** Uso de `UIImpactFeedbackGenerator` ao confirmar aplicação de vacinas ou salvar perfis.

### 5.4. Privacidade e Conformidade
* **LGPD / GDPR / Apple App Store Guidelines:**
  * Nenhum dado de saúde do animal ou dado pessoal do tutor é enviado para servidores de terceiros no MVP.
  * Cumprimento estrito da política de privacidade Apple (Privacy Nutrition Labels limpos no App Store Connect).

---

## 6. Roadmap Pós-MVP (Visão de Futuro)

1. **v1.1:** Módulo de Medicamentos Contínuos, Antipulgas e Vermífugos.
2. **v1.2:** Integração com Apple Calendar (`EventKit`) e App Intents para suporte à Siri e Atalhos (Shortcuts).
3. **v1.3:** Suporte a compartilhamento familiar via *iCloud Share Group* (permite que duas pessoas na mesma casa atualizem os dados do gato).