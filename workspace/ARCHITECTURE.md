# Especificacao de Arquitetura Tecnica - PurrVax

**Produto:** PurrVax - Gestao e Controle Vacinal para Felinos  
**Plataforma Alvo:** iOS 17.0+ / iPadOS 17.0+  
**Autor:** Arquiteto de Software Mobile Sênior & Tech Lead  
**Versao Documento:** 1.0  
**Status:** Aprovado para Desenvolvimento  

---

## 1. Visao Geral e Principios de Arquitetura

O PurrVax e um aplicativo iOS nativo concebido sob os principios de **Local-First**, **Privacy-by-Design** e **Zero-Backend Proprietary Dependency**. Toda a persistencia e sincronizacao de dados ocorrem localmente no dispositivo e na conta iCloud privada do usuario.

### 1.1 Principios Orientadores
* **Local-First Architecture:** O aplicativo e 100% funcional sem conectividade de rede. As operacoes de leitura e escrita sao executadas instantaneamente no banco de dados local.
* **Declarative & Reactive:** Interface inteiramente desenvolvida em SwiftUI com fluxo de dados unidirecional baseado em macros `@Observable` do Swift 5.9+/Swift 6.
* **Strict Concurrency Safety:** Preparado para o modelo de concorrencia do Swift 6 (`Sendable`, `@MainActor`, `async/await`), garantindo thread safety na manipulacao do context do banco de dados.
* **Modularizacao via Swift Package Manager (SPM):** Arquitetura desacoplada em pacotes locais Swift para isolar responsabilidades, acelerar tempos de compilacao e viabilizar testes unitarios isolados.

---

## 2. Arquitetura Modular e Camadas

O projeto adota uma arquitetura modular baseada em funcionalidade e camadas (*Feature & Layer Modularization*). Cada modulo e um pacote Swift local dentro do workspace.

### 2.1 Visao de Modulos e Dependencias

```
+-------------------------------------------------------------------+
|                           AppHost (Main Target)                   |
+-------------------------------------------------------------------+
       |                    |                    |            |
       v                    v                    v            v
+---------------+  +---------------+  +--------------+  +---------------+
| FeatureProfile|  | FeatureVaccine|  |FeatureNotification| FeatureExport|
+---------------+  +---------------+  +--------------+  +---------------+
       \                    |                    /            /
        \                   |                   /            /
         v                  v                  v            v
      +--------------------------------------------------------+
      |                   PurrVaxUI (Design System)            |
      +--------------------------------------------------------+
                                    |
                                    v
      +--------------------------------------------------------+
      |               PurrVaxData (Models & Persist)           |
      +--------------------------------------------------------+
                                    |
                                    v
      +--------------------------------------------------------+
      |                PurrVaxKit (Core & Services)            |
      +--------------------------------------------------------+
```

### 2.2 Responsabilidades de Cada Modulo

1. **AppHost (Main App Target):**
   * Configura o `ModelContainer` do SwiftData e injeta no ambiente SwiftUI (`.modelContainer(...)`).
   * Gerencia o roteamento raiz da aplicacao (TabBar, NavigationStack global).
   * Registra handlers de `UNUserNotificationCenterDelegate` e responde aos disparos de Rich Notifications.

2. **PurrVaxKit (Core Services & Utilities):**
   * Utilitarios de sistema: wrappers de Notificacoes Locais, servico de gerenciamento de arquivos (FileStorageService), extensoes de tipos basicos (`Date`, `String`, `Data`).
   * Protocolos centrais do sistema de logs e tratamento de erros.

3. **PurrVaxData (Domain & Data Layer):**
   * Entidades do SwiftData (`CatProfile`, `VaccineRecord`, `VaccineCatalogItem`).
   * Schema e migracoes de banco de dados (`SchemaMigrationPlan`).
   * Repositorios de dados abstratos e concretos (`CatRepository`, `VaccineRepository`).

4. **PurrVaxUI (Design System):**
   * Componentes reutilizaveis de UI (botoes felinos, cards de status vacinal, pickers customizados, estilos de texto, paleta de cores para modo Claro/Escuro).
   * Tokens de design (espacamento, tipografia Dynamic Type, feedback haptico com `UIImpactFeedbackGenerator`).

5. **Feature Modules (`FeatureProfile`, `FeatureVaccine`, `FeatureNotification`, `FeatureExport`):**
   * **FeatureProfile:** CRUD do perfil do gato, selecao de foto, indicacao de FIV/FeLV e alternador de perfil (Profile Switcher).
   * **FeatureVaccine:** Dashboard vacinal, catalogo padrao felino (V3, V4, V5, Raiva), registro de doses aplicadas/futuras e timeline.
   * **FeatureNotification:** Agendador de alertas de reforço vacinal e configuracao de antecedencia.
   * **FeatureExport:** Engine de renderizacao e compartilhamento de PDF da carteira vacinal digital.

6. **PurrVaxWidget (Widget Target):**
   * Extension isolada para Widgets da Tela Inicial e Tela de Bloqueio (WidgetKit).
   * Compartilha o container SwiftData via App Group (`group.com.purrvax.app`).

---

## 3. Modelagem de Dados e Compatibilidade CloudKit

Para garantir sincronizacao perfeita com o CloudKit sem conflitos ou erros de migracao, os modelos SwiftData cumprem rigorosamente os requisitos da Apple para schemas CloudKit:
1. Todas as propriedades possuem valores padrao (*default values*) ou sao opcionais.
2. Relacionamentos entre modelos sao opcionais ou possuem valor inicial definido, com `@Relationship(deleteRule: .cascade, inverse: ...)` explicitamente mapeado.
3. Nao sao utilizadas restricoes `@Attribute(.unique)` diretas que violam restricoes do CloudKit no iOS 17. A unicidade de registros e garantida pelo `UUID` primario nativo da entidade.

### 3.1 Diagrama Entidade-Relacionamento (ERD)

```
+------------------------------------+
|             CatProfile             |
+------------------------------------+
| id: UUID                           |
| name: String                       |
| birthDate: Date?                   |
| isEstimatedAge: Bool               |
| genderRaw: String                  |
| breed: String                      |
| coatColor: String?                 |
| microchipNumber: String?           |
| isNeutered: Bool                   |
| fivFelvStatusRaw: String           |
| photoFilename: String?             |
| createdAt: Date                    |
| updatedAt: Date                    |
| vaccineRecords: [VaccineRecord]?   |  <---> 1:N Cascade
+------------------------------------+
                  |
                  | 1
                  |
                  | N
+------------------------------------+        +------------------------------------+
|           VaccineRecord            |        |         VaccineCatalogItem         |
+------------------------------------+        +------------------------------------+
| id: UUID                           |        | id: UUID                           |
| vaccineName: String                |        | codeName: String                   |
| categoryRaw: String                |        | displayName: String                |
| applicationDate: Date              |        | descriptionText: String            |
| nextDoseDate: Date?                |        | defaultIntervalDays: Int?          |
| batchNumber: String?               |        | isSystemDefault: Bool              |
| manufacturer: String?              |        +------------------------------------+
| veterinarianName: String?          |
| clinicName: String?                |
| photoFilename: String?             |
| isApplied: Bool                    |
| notes: String?                     |
| cat: CatProfile?                   |  <---> N:1 Inverse
+------------------------------------+
```

### 3.2 Definicao de Codigo dos Modelos SwiftData

```swift
import Foundation
import SwiftData

// Enumerações Codificáveis

public enum Gender: String, Codable, CaseIterable {
    case male = "male"
    case female = "female"
    case unknown = "unknown"
}

public enum FivFelvStatus: String, Codable, CaseIterable {
    case negative = "negative"
    case fivPositive = "fiv_positive"
    case felvPositive = "felv_positive"
    case doublePositive = "double_positive"
    case untested = "untested"
}

public enum VaccineCategory: String, Codable, CaseIterable {
    case v3 = "v3"
    case v4 = "v4"
    case v5 = "v5"
    case rabies = "rabies"
    case felvSingle = "felv_single"
    case custom = "custom"
}

// Entidade: CatProfile

@Model
public final class CatProfile {
    public var id: UUID = UUID()
    public var name: String = ""
    public var birthDate: Date? = nil
    public var isEstimatedAge: Bool = false
    public var genderRaw: String = Gender.unknown.rawValue
    public var breed: String = "SRD"
    public var coatColor: String? = nil
    public var microchipNumber: String? = nil
    public var isNeutered: Bool = false
    public var fivFelvStatusRaw: String = FivFelvStatus.untested.rawValue
    public var photoFilename: String? = nil
    public var createdAt: Date = Date()
    public var updatedAt: Date = Date()
    
    @Relationship(deleteRule: .cascade, inverse: \VaccineRecord.cat)
    public var vaccineRecords: [VaccineRecord]? = []

    public init(
        id: UUID = UUID(),
        name: String,
        birthDate: Date? = nil,
        isEstimatedAge: Bool = false,
        gender: Gender = .unknown,
        breed: String = "SRD",
        coatColor: String? = nil,
        microchipNumber: String? = nil,
        isNeutered: Bool = false,
        fivFelvStatus: FivFelvStatus = .untested,
        photoFilename: String? = nil
    ) {
        self.id = id
        self.name = name
        self.birthDate = birthDate
        self.isEstimatedAge = isEstimatedAge
        self.genderRaw = gender.rawValue
        self.breed = breed
        self.coatColor = coatColor
        self.microchipNumber = microchipNumber
        self.isNeutered = isNeutered
        self.fivFelvStatusRaw = fivFelvStatus.rawValue
        self.photoFilename = photoFilename
        self.createdAt = Date()
        self.updatedAt = Date()
        self.vaccineRecords = []
    }
    
    public var gender: Gender {
        get { Gender(rawValue: genderRaw) ?? .unknown }
        set { genderRaw = newValue.rawValue }
    }
    
    public var fivFelvStatus: FivFelvStatus {
        get { FivFelvStatus(rawValue: fivFelvStatusRaw) ?? .untested }
        set { fivFelvStatusRaw = newValue.rawValue }
    }
}

// Entidade: VaccineRecord

@Model
public final class VaccineRecord {
    public var id: UUID = UUID()
    public var vaccineName: String = ""
    public var categoryRaw: String = VaccineCategory.custom.rawValue
    public var applicationDate: Date = Date()
    public var nextDoseDate: Date? = nil
    public var batchNumber: String? = nil
    public var manufacturer: String? = nil
    public var veterinarianName: String? = nil
    public var clinicName: String? = nil
    public var photoFilename: String? = nil
    public var isApplied: Bool = true
    public var notes: String? = nil
    
    public var cat: CatProfile? = nil

    public init(
        id: UUID = UUID(),
        vaccineName: String,
        category: VaccineCategory = .custom,
        applicationDate: Date = Date(),
        nextDoseDate: Date? = nil,
        batchNumber: String? = nil,
        manufacturer: String? = nil,
        veterinarianName: String? = nil,
        clinicName: String? = nil,
        photoFilename: String? = nil,
        isApplied: Bool = true,
        notes: String? = nil,
        cat: CatProfile? = nil
    ) {
        self.id = id
        self.vaccineName = vaccineName
        self.categoryRaw = category.rawValue
        self.applicationDate = applicationDate
        self.nextDoseDate = nextDoseDate
        self.batchNumber = batchNumber
        self.manufacturer = manufacturer
        self.veterinarianName = veterinarianName
        self.clinicName = clinicName
        self.photoFilename = photoFilename
        self.isApplied = isApplied
        self.notes = notes
        self.cat = cat
    }
    
    public var category: VaccineCategory {
        get { VaccineCategory(rawValue: categoryRaw) ?? .custom }
        set { categoryRaw = newValue.rawValue }
    }
}

// Entidade: VaccineCatalogItem

@Model
public final class VaccineCatalogItem {
    public var id: UUID = UUID()
    public var codeName: String = ""
    public var displayName: String = ""
    public var descriptionText: String = ""
    public var defaultIntervalDays: Int? = 365
    public var isSystemDefault: Bool = true

    public init(
        id: UUID = UUID(),
        codeName: String,
        displayName: String,
        descriptionText: String,
        defaultIntervalDays: Int? = 365,
        isSystemDefault: Bool = true
    ) {
        self.id = id
        self.codeName = codeName
        self.displayName = displayName
        self.descriptionText = descriptionText
        self.defaultIntervalDays = defaultIntervalDays
        self.isSystemDefault = isSystemDefault
    }
}
```

---

## 4. Estratégia de Persistência, Armazenamento de Mídia e Sincronização

### 4.1 Configuracao do SwiftData + CloudKit
O banco de dados SwiftData sera configurado apontando para um App Group compartilhado (`group.com.purrvax.app`), permitindo que a Main App e o Widget Extension acessem exatamente o mesmo container de dados.

```swift
import SwiftData
import Foundation

public final class DataContainerFactory {
    public static func createContainer(inMemory: Bool = false) -> ModelContainer {
        let schema = Schema([
            CatProfile.self,
            VaccineRecord.self,
            VaccineCatalogItem.self
        ])
        
        let appGroupURL = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: "group.com.purrvax.app"
        )?.appendingPathComponent("PurrVax.store")
        
        let config: ModelConfiguration
        if inMemory {
            config = ModelConfiguration(isStoredInMemoryOnly: true)
        } else if let appGroupURL = appGroupURL {
            config = ModelConfiguration(
                url: appGroupURL,
                cloudKitDatabase: .private("iCloud.com.purrvax.app")
            )
        } else {
            config = ModelConfiguration(cloudKitDatabase: .private("iCloud.com.purrvax.app"))
        }
        
        do {
            let container = try ModelContainer(for: schema, configurations: [config])
            return container
        } catch {
            fatalError("Falha critica ao inicializar ModelContainer: \(error)")
        }
    }
}
```

### 4.2 Estrategia de Armazenamento de Imagens
Fotos de gatos e frascos de vacina **nao sao armazenadas diretamente como Data/BLOB no SwiftData** para evitar o inchaço do arquivo SQLite e gargalos de sincronizacao.
* **Formatos Aceitos:** HEIC / JPEG comprimidos (resolucao maxima 1084x1084px, compressao de qualidade 0.75).
* **Local de Armazenamento:** Diretorio `Library/Application Support/Media/` dentro do Container do App Group.
* **Referencia no Banco:** Somente o nome do arquivo (`UUID.heic`) e gravado no campo `photoFilename` das entidades `CatProfile` e `VaccineRecord`.
* **Gerenciador de Mídia (`ImageStoreService`):**
  - Responsavel por salvar, carregar e deletar arquivos de imagem.
  - Implementa um cache em memoria em duas camadas (`NSCache<NSString, UIImage>`) para garantir rolagem fluida em listas e dashboards.

---

## 5. Estratégia de Notificações, Background Tasks e Widgets

### 5.1 Agendamento de Alertas Vacinais (`NotificationService`)
Utiliza a API nativa `UNUserNotificationCenter` local, sem dependencia de push remoto.

* **Regras de Agendamento de Reforço:**
  * Alertas sao agendados no momento em que uma vacina com `nextDoseDate` e cadastrada ou atualizada.
  * Gatilhos configuraveis pelo usuario:
    - 30 dias antes da data do reforço.
    - 7 dias antes.
    - 1 dia antes.
    - No dia do reforço (as 09:00 no fuso horario local).
* **Identificadores Únicos:** Cada notificacao possui `identifier` formatado como `vaccine-reminder-[VaccineRecord.id]-[offsetDays]`.

### 5.2 Rich Notifications e Categorias Interativas
O aplicativo registra a categoria `VACCINE_REMINDER_CATEGORY` com duas açoes interativas (`UNNotificationAction`):
1. **Açao: `ACTION_MARK_APPLIED`**
   - Executa em background.
   - Atualiza a propriedade `isApplied = true` no `VaccineRecord`, agenda a proxima dose (se aplicavel) e atualiza os Widgets (`WidgetCenter.shared.reloadAllTimelines()`).
2. **Açao: `ACTION_SNOOZE_1DAY`**
   - Adia o alerta agendando novo disparo para 24 horas apos a acao.

### 5.3 Integracao de Widgets (`WidgetKit`)
* O widget consulta o `ModelContainer` compartilhado via App Group.
* Exibe os proximos gatos com vacinas a vencer nos proximos 30 dias ou atrasadas.
* Sempre que um registro vacinal e modificado na app principal ou via Notificacao Interativa, e disparado:
  `WidgetCenter.shared.reloadTimelines(ofKind: "PurrVaxStatusWidget")`.

---

## 6. Engine de Geração de PDF (Carteira Vacinal Digital)

A geracao de PDF (`ExportService`) e 100% local, utilizando `SwiftUI` + `ImageRenderer` (no iOS 16+) combinado com `UIGraphicsPDFRenderer` para garantida de renderizacao em alta resolução e formato A4.

### 6.1 Fluxo de Produçao do PDF
1. A Feature `FeatureExport` monta a view SwiftUI `VaccinationPassportPDFView(cat: CatProfile, records: [VaccineRecord])`.
2. O layout da view possui dimensões fixas equivalentes ao papel A4 (595.2 x 841.8 pontos a 72 DPI).
3. O `UIGraphicsPDFRenderer` gera o arquivo PDF no diretorio temporario do app (`NSTemporaryDirectory()`).
4. É apresentado a `UIActivityViewController` nativa da Apple para que o usuario possa salvar em Arquivos, enviar via WhatsApp, Mail ou AirDrop.

---

## 7. Estrutura de Diretórios do Projeto Xcode

```
PurrVaxWorkspace/
├── PurrVax.xcworkspace
├── AppHost/                              # App Target Principal
│   ├── App/
│   │   ├── PurrVaxApp.swift             # Entry point SwiftUI (@main)
│   │   └── AppDelegate.swift            # Setup de Push local / UNUserNotificationCenterDelegate
│   ├── Navigation/
│   │   ├── RootTabView.swift            # Navegacao principal por abas
│   │   └── AppRouter.swift              # Gerenciador de rotas e deep links
│   ├── Resources/
│   │   ├── Assets.xcassets
│   │   ├── Preview Content/
│   │   └── Info.plist
│   └── Configurations/
│       ├── PurrVax.entitlements         # App Groups & CloudKit Capabilities
│       └── SharedConfig.xcconfig
│
├── Packages/                             # Swift Package Manager Local Packages
│   │
│   ├── PurrVaxKit/                      # Core Utilities & Infrastructure
│   │   ├── Sources/PurrVaxKit/
│   │   │   ├── Extensions/              # Date+, String+, Data+
│   │   │   ├── FileStorage/             # ImageStoreService, FileHelpers
│   │   │   ├── Notifications/           # NotificationManager, LocalNotificationScheduler
│   │   │   └── Logging/                 # Logger service base
│   │   └── Tests/PurrVaxKitTests/
│   │
│   ├── PurrVaxData/                     # Model Layer & Persistence
│   │   ├── Sources/PurrVaxData/
│   │   │   ├── Models/                  # CatProfile, VaccineRecord, VaccineCatalogItem
│   │   │   ├── Enums/                   # Gender, FivFelvStatus, VaccineCategory
│   │   │   ├── Container/               # DataContainerFactory
│   │   │   ├── Repositories/            # CatRepository, VaccineRepository
│   │   │   └── Seed/                    # InitialCatalogSeed (V3, V4, V5, Raiva)
│   │   └── Tests/PurrVaxDataTests/
│   │
│   ├── PurrVaxUI/                       # Shared UI & Design System
│   │   ├── Sources/PurrVaxUI/
│   │   │   ├── Components/              # PrimaryButton, CatAvatarView, VaccineBadgeView
│   │   │   ├── Modifiers/               # HapticFeedbackModifier, CardStyleModifier
│   │   │   └── Tokens/                  # ColorTokens, SpacingTokens, FontTokens
│   │   └── Tests/PurrVaxUITests/
│   │
│   ├── FeatureProfile/                  # Profile Management Feature
│   │   ├── Sources/FeatureProfile/
│   │   │   ├── Views/                   # CatProfileListView, CatFormView, ProfileHeaderView
│   │   │   ├── ViewModels/              # CatProfileViewModel, CatFormViewModel
│   │   │   └── Components/              # ProfileSwitcherSheet
│   │   └── Tests/FeatureProfileTests/
│   │
│   ├── FeatureVaccine/                  # Vaccine Catalog & Record Feature
│   │   ├── Sources/FeatureVaccine/
│   │   │   ├── Views/                   # VaccineDashboardView, AddVaccineRecordView, TimelineView
│   │   │   ├── ViewModels/              # VaccineDashboardViewModel, VaccineRecordViewModel
│   │   │   └── Components/              # VaccineStatusCard, DoseRowView
│   │   └── Tests/FeatureVaccineTests/
│   │
│   ├── FeatureNotification/             # Notification Settings & Scheduling Feature
│   │   ├── Sources/FeatureNotification/
│   │   │   ├── Views/                   # NotificationSettingsView
│   │   │   └── Services/                # VaccineNotificationHandler
│   │   └── Tests/FeatureNotificationTests/
│   │
│   └── FeatureExport/                   # PDF Passport Export Feature
│       ├── Sources/FeatureExport/
│       │   ├── Views/                   # PassportPDFTemplateView
│       │   ├── Services/                # PDFExportEngine
│       │   └── Components/              # ShareSheetPresenter
│       └── Tests/FeatureExportTests/
│
└── PurrVaxWidget/                        # Widget Target (Lock Screen / Home Screen)
    ├── Sources/
    │   ├── PurrVaxWidgetBundle.swift    # Entry point do WidgetKit
    │   ├── Widgets/                     # NextVaccineWidget
    │   ├── Providers/                   # VaccineTimelineProvider
    │   └── Views/                       # WidgetMediumView, WidgetSmallView, LockScreenWidgetView
    └── Info.plist
```

---

## 8. Registros de Decisao de Arquitetura (ADRs)

### ADR 001: Adocao do SwiftData com CloudKit Sync em Vez de Core Data Puro ou Firebase
* **Status:** Aprovado
* **Contexto:** O PurrVax exige persistencia local de alto desempenho com sincronizacao automatica entre dispositivos Apple do usuario sem necessidade de servidores proprios nem criacao de contas com email/senha.
* **Decisao:** Adotar SwiftData nativo com integracao CloudKit (Private Database).
* **Consequencias:**
  * *Positivas:* Desenvolvimento declarativo limpo, zero custo de servidor backend, privacidade total dos dados do usuario, compatibilidade total com SwiftUI e iOS 17+.
  * *Mitigacoes:* Os modelos de dados precisam obrigatoriamente seguir as regras de compatibilidade CloudKit (propriedades opcionais/valores padrao, relacionamentos sem restricoes complexas de unicidade).

### ADR 002: Modularizacao via Swift Packages Locais (SPM)
* **Status:** Aprovado
* **Contexto:** Manter todo o codigo em um unico target do Xcode resulta em alto acoplamento, dificuldades de reuso pelo Target do Widget e tempos de compilacao elevados.
* **Decisao:** Dividir a aplicacao em pacotes Swift locais no workspace (`PurrVaxData`, `PurrVaxKit`, `PurrVaxUI`, `FeatureProfile`, `FeatureVaccine`, `FeatureNotification`, `FeatureExport`).
* **Consequencias:**
  * *Positivas:* Compilacao paralela e mais rápida, forte isolamento de escopo (acesso `public` explicito), compartilhamento facil de dados e UI entre App Host e Widget Extension, facilidade para escrever testes unitarios.
  * *Mitigacoes:* Exige gerenciamento cuidadoso do grafo de dependencias para evitar dependencias circulares.

### ADR 003: Armazenamento de Fotos no FileSystem com Referencia por UUID
* **Status:** Aprovado
* **Contexto:** O cadastro de gatos e frascos de vacina inclui fotos. Armazenar imagens brutas como `Data` no banco de dados SwiftData causa degradaçao de performance de leitura do SQLite e estouro de limites de sincronizacao CloudKit.
* **Decisao:** Salvar imagens comprimidas em HEIC/JPEG na pasta de documentos do App Group e salvar no SwiftData apenas a String `photoFilename` contendo o nome do arquivo.
* **Consequencias:**
  * *Positivas:* O banco SwiftData permanece extremamente leve e rapido. As consultas em listas nao carregam imagens pesadas em memoria.
  * *Mitigacoes:* O `ImageStoreService` e responsavel por excluir o arquivo de foto no FileSystem quando uma entidade e deletada (cascade cleanup manual de imagens).

### ADR 004: Geracao Nativa de PDF via ImageRenderer e UIGraphicsPDFRenderer
* **Status:** Aprovado
* **Contexto:** A funcionalidade de exportacao de carteira vacinal exige a geracao de um documento PDF formatado.
* **Decisao:** Utilizar componentes nativos do iOS (SwiftUI + `ImageRenderer` + `UIGraphicsPDFRenderer`), dispensando bibliotecas de terceiros (como WebViews ou SDKs externos de PDF).
* **Consequencias:**
  * *Positivas:* Zero peso adicional no binario do app, total controle sobre a estilizacao do PDF, garantia de privacidade dos dados de saude animal.
  * *Mitigacoes:* A paginacao automatica para historicos muito longos deve ser tratada no layout SwiftUI calculando a quantidade de itens por pagina.

### ADR 005: Atualizacao de Widgets via AppIntents e Container Compartilhado
* **Status:** Aprovado
* **Contexto:** Os widgets da Tela Inicial e Tela de Bloqueio precisam exibir dados atualizados das vacinas sem defasagem.
* **Decisao:** Configurar o container SwiftData no App Group `group.com.purrvax.app` e disparar `WidgetCenter.shared.reloadAllTimelines()` em todas as operacoes de mutacao vacinal.
* **Consequencias:**
  * *Positivas:* Dados do widget sempre sincronizados em tempo real com o app.
  * *Mitigacoes:* Requer configuracao adequada das Entitlements no App Store Connect e nos perfis de provisionamento.
