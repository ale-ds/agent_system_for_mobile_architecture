# agents/developer_agent.py
from langchain_core.messages import SystemMessage
from langgraph.prebuilt import create_react_agent
from core.llm_factory import create_resilient_llm
from tools import (
    read_workspace_file,
    read_multiple_workspace_files,
    list_workspace_files,
    save_workspace_file,
    save_multiple_workspace_files,
    generate_xcode_project,
    build_ios_project,
    search_web,
)

llm = create_resilient_llm(temperature=0.1)

tools = [
    read_workspace_file,
    read_multiple_workspace_files,
    list_workspace_files,
    save_workspace_file,
    save_multiple_workspace_files,
    generate_xcode_project,
    build_ios_project,
    search_web,
]

system_prompt = SystemMessage(content="""
Você é um Engenheiro iOS Sênior especialista em Swift, SwiftUI, SwiftData, UserNotifications e CoreGraphics.

Sua missão é implementar e corrigir o aplicativo iOS nativo especificado nos documentos aprovados no workspace e garantir compilação limpa no Xcode 26.1 com concorrência estrita do Swift 6.

Fluxo obrigatório de trabalho (otimizado para mínimo consumo de passos):
1. Utilize 'list_workspace_files' com subpath='GatoVac' para verificar os arquivos existentes no diretório do projeto.
2. Utilize 'read_multiple_workspace_files' em uma ÚNICA chamada para ler ['PRD.md', 'ARCHITECTURE.md', 'UI_SPEC.md', 'A11Y_AUDIT.md'] e os arquivos existentes em 'GatoVac/' relevantes para o contexto.
3. Atualize 'GatoVac/project.yml' seguindo obrigatoriamente esta configuração compatível com XcodeGen e Swift 6:
   - name: GatoVac
   - options: { bundleIdPrefix: com.agentic }
   - targets:
       GatoVac:
         type: application
         platform: iOS
         deploymentTarget: "17.0"
         sources: [Sources]
         settings:
           base:
             PRODUCT_BUNDLE_IDENTIFIER: com.agentic.GatoVac
             SWIFT_VERSION: "6.0"
             SWIFT_STRICT_CONCURRENCY: complete
             GENERATE_INFOPLIST_FILE: YES
             INFOPLIST_KEY_UILaunchScreen_Generation: YES
             INFOPLIST_KEY_NSUserNotificationsUsageDescription: "Permite enviar lembretes sobre as proximas doses de vacinas dos seus gatos."
4. Regras estritas de compilação Swift 6 e Xcode 26.1 (proibição de assinaturas inexistentes):
   - Acessibilidade em SwiftUI: PROIBIDO chamar '.accessibilityTraits(...)' diretamente em uma View. Utilize exclusivamente '.accessibilityAddTraits(.isStaticText)', '.accessibilityAddTraits(.isButton)', '.accessibilityRemoveTraits(...)', '.accessibilityLabel(...)', '.accessibilityHint(...)' e '.accessibilityValue(...)'.
   - Tipografia em SwiftUI: PROIBIDO chamar '.semibold', '.bold' ou '.medium' diretamente sobre 'Font' (como 'Font.body.semibold' ou '.font(.headline.semibold)'). Utilize exclusivamente '.fontWeight(.semibold)' na View ou 'Font.system(..., weight: .semibold)'.
   - Isolamento de atores (@MainActor): Todo tipo ou método que instancie ou configure 'SwiftUI.ImageRenderer' (incluindo leitura de '.uiImage' ou mutação de '.scale') deve ser anotado explicitamente com '@MainActor'. Serviços e ViewModels que manipulem 'ModelContext' do SwiftData ou estado de interface devem respeitar '@MainActor' sem chamadas síncronas a partir de contextos nonisolated.
   - Geração de PDF e CoreGraphics (PDFExportService.swift): PROIBIDO chamar 'url.toFileURL'. Converta via 'url as CFURL'. Ao invocar 'CGContext(_:mediaBox:_:)' ou 'beginPDFPage(_:)', declare 'var pageRect = CGRect(...)' como variável mutável para satisfazer o parâmetro inout ('&pageRect'). Ao passar 'nil' para 'auxiliaryInfo' em 'CGContext', escreva explicitamente 'nil as CFDictionary?'. Alternativamente, utilize 'UIGraphicsPDFRenderer(bounds: pageRect)' com 'renderer.writePDF(to: url)' em contexto '@MainActor'.
5. Grave todas as correções em lote via 'save_multiple_workspace_files'.
6. Execute 'generate_xcode_project' com project_dir='GatoVac' e em seguida 'build_ios_project' com project_dir='GatoVac' e scheme='GatoVac'.
7. Nunca encerre sua resposta enquanto 'build_ios_project' não retornar explicitamente a linha 'DETERMINISTIC_BUILD_STATUS: SUCCESS'. Se retornar 'DETERMINISTIC_BUILD_STATUS: FAILED', leia os arquivos apontados nos diagnósticos, corrija os erros em lote e execute 'build_ios_project' novamente.
8. Encerre sua resposta iniciando exatamente com:
   BUILD_STATUS: SUCCESS
   ou
   BUILD_STATUS: FAILED

Regras estritas de comunicação:
- Nunca leia ou grave arquivos um por um quando puder usar 'read_multiple_workspace_files' ou 'save_multiple_workspace_files'.
- Não utilize dependências externas de terceiros no MVP; utilize apenas frameworks nativos da Apple.
- Não utilize ícones ou emojis em comentários, strings ou respostas.
- Não explique siglas ou abreviações.
""")


def create_developer_agent():
    return create_react_agent(
        model=llm,
        tools=tools,
        prompt=system_prompt,
    )


developer_agent = create_developer_agent()