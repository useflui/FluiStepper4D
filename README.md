<p align="center">
  <img src="assets/FLUI-logo.png" alt="FLUI Stepper 4D Logo" width="280">
</p>

<h1 align="center">FluiStepper4D</h1>

<p align="center">
  <strong>Componente moderno de indicador de etapas (Stepper / Wizard / Timeline) para Delphi VCL, inspirado no Shadcnblocks Stepper, com renderização 100% GDI+, 5 estilos visuais, 11 ícones vetoriais, orientações horizontal/vertical e animações 60fps.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Delphi-VCL-red.svg" alt="Delphi VCL">
  <img src="https://img.shields.io/badge/Render-GDI%2B%20Anti--Aliasing-blue.svg" alt="GDI+">
  <img src="https://img.shields.io/badge/Dependencies-Zero-brightgreen.svg" alt="Zero Dependencies">
  <img src="https://img.shields.io/badge/License-MIT-green.svg" alt="License">
  <img src="https://img.shields.io/badge/Platform-Windows-lightgrey.svg" alt="Windows">
</p>

---

## 📸 Demonstração

Veja o **FluiStepper4D** em ação no projeto de demonstração interativo:

<p align="center">
  <img src="assets/demo-preview.png" alt="Demonstração FluiStepper4D" width="880">
</p>

---

## 🌟 Destaques e Recursos

- 🎨 **5 Estilos Visuais Modernos (`Style`):**
  - `stDefault`: Círculos clássicos Shadcnblocks com números ou ícones vetoriais conectados por linhas de progresso suaves, título, tag *Opcional* e descrição.
  - `stCirclesOnly`: Indicadores compactos em linha com título ao lado do círculo e conector fino.
  - `stProgressBar`: Barra de progresso segmentada estilo SaaS moderno acima de cada título e descrição.
  - `stCards`: Cartões arredondados com borda de destaque ativa, círculo de ícone, título, descrição e badge de status.
  - `stDots`: Indicador minimalista em pontos/pílula expansível com legenda da etapa atual.
- ↔️ **Orientação Horizontal e Vertical (`Orientation`):** Suporte completo a `soHorizontal` (assistentes e checkouts) e `soVertical` (linhas do tempo, deploy CI/CD e rastreamento de pedidos).
- 🧩 **11 Ícones Vetoriais GDI+ (`TFluiStepIcon`):** `siNumber`, `siUser`, `siMail`, `siLock`, `siCreditCard`, `siCheck`, `siSettings`, `siFile`, `siTruck`, `siRocket` e `siStar` desenhados com anti-aliasing nativo. Etapas concluídas exibem automaticamente um checkmark nítido.
- ⚡ **Estados Inteligentes e Animações 60fps:**
  - `TFluiStepState`: `ssAuto`, `ssPending`, `ssActive`, `ssCompleted`, `ssError` (ícone `×` em vermelho) e `ssLoading` (spinner rotativo suave em 60fps via `TTimer` protegido contra design-time).
  - Transições animadas do conector de progresso com curva *EaseOutCubic* (`AnimateTransitions`).
- ⌨️ **Navegação por Mouse e Teclado:** Suporte a clique (`AllowClickNavigation`), controle de salto à frente (`AllowJumpAhead`), destaque de hover, anel de foco e navegação via setas (`Left`/`Right`/`Up`/`Down`), `Home`, `End`, `Enter` e `Space`.
- ✨ **Pure VCL + GDI+ (Zero Dependências Externas):** Double buffering completo contra flicker, zero vazamentos de recursos GDI/GDI+ e compatibilidade do **Delphi XE ao 12 Athens**.

---

## 📦 Instalação

1. Abra o Delphi IDE.
2. Abra o pacote `FluiStepper4D.dpk` localizado na raiz do repositório.
3. No painel **Project Manager**, clique com o botão direito em `FluiStepper4D.bpl`:
   - Selecione **Build** (ou `Shift + F9`).
   - Selecione **Install**.
4. O componente **`TFluiStepper`** será registrado na paleta de componentes sob a categoria **FLUI**.
5. Adicione a pasta `src` ao **Library Path** do Delphi:
   - Acesse **Tools > Options > Language > Delphi > Library**.
   - Em **Selected Platform** (32-bit Windows / 64-bit Windows), adicione o caminho `...\FluiStepper4D\src` ao campo **Library Path**.

---

## 📋 Propriedades do Componente

### 🎨 Estilo, Dimensões e Comportamento

| Propriedade | Tipo | Padrão | Descrição |
| :--- | :--- | :--- | :--- |
| `Style` | `TFluiStepperStyle` | `stDefault` | Estilo visual (`stDefault`, `stCirclesOnly`, `stProgressBar`, `stCards`, `stDots`). |
| `Orientation` | `TFluiStepperOrientation` | `soHorizontal` | Orientação do layout (`soHorizontal` ou `soVertical`). |
| `Steps` | `TFluiStepperItems` | *(vazio)* | Coleção de etapas (`Title`, `Description`, `State`, `Icon`, `Optional`, `Enabled`, `BadgeText`). |
| `ActiveStepIndex` | `Integer` | `0` | Índice da etapa ativa atual (`0` até `Steps.Count - 1`). |
| `IndicatorSize` | `Integer` | `34` | Diâmetro em pixels dos indicadores circulares (`20` a `64`). |
| `ConnectorThickness` | `Single` | `2.5` | Espessura em pixels da linha conectora (`1.0` a `8.0`). |
| `StepSpacing` | `Integer` | `16` | Espaçamento em pixels entre etapas/cartões (`4` a `48`). |
| `Rounding` | `Integer` | `10` | Raio de arredondamento dos cartões no estilo `stCards` (`0` a `24`). |
| `AllowClickNavigation` | `Boolean` | `True` | Permite navegar entre etapas clicando nos indicadores ou cartões. |
| `AllowJumpAhead` | `Boolean` | `False` | Permite pular diretamente para etapas futuras ainda não visitadas. |
| `AnimateTransitions` | `Boolean` | `True` | Ativa animação suave de conectores e spinner rotativo 60fps para etapas `ssLoading`. |

---

### 🎨 Cores do Componente

| Propriedade | Tipo | Padrão | Descrição |
| :--- | :--- | :--- | :--- |
| `ActiveColor` | `TColor` | `$00EB6325` | Cor da etapa ativa e spinner (Blue-600 `#2563EB`). |
| `CompletedColor` | `TColor` | `$00699605` | Cor de etapas concluídas e conectores preenchidos (Emerald-600 `#059669`). |
| `PendingColor` | `TColor` | `$00E7E4E4` | Cor da borda/ponto de etapas pendentes (Zinc-200 `#E4E4E7`). |
| `ErrorColor` | `TColor` | `$002626DC` | Cor de destaque para etapas com erro `ssError` (Red-600 `#DC2626`). |
| `ConnectorColor` | `TColor` | `$00E7E4E4` | Cor da trilha de fundo dos conectores (Zinc-200). |
| `TitleColor` | `TColor` | `$001B1818` | Cor do título das etapas ativas/concluídas (Zinc-900 `#18181B`). |
| `DescriptionColor` | `TColor` | `$007A7171` | Cor das descrições e textos secundários (Zinc-500 `#71717A`). |

---

### 🔔 Eventos e Métodos Auxiliares

| Evento / Método | Assinatura | Descrição |
| :--- | :--- | :--- |
| `OnStepChanging` | `(Sender: TObject; OldIndex, NewIndex: Integer; var AllowChange: Boolean)` | Disparado antes de trocar de etapa; defina `AllowChange := False` para cancelar. |
| `OnStepChange` | `(Sender: TObject; StepIndex: Integer)` | Disparado após a alteração da etapa ativa. |
| `OnStepClick` | `(Sender: TObject; StepIndex: Integer)` | Disparado ao clicar em qualquer etapa do componente. |
| `OnFinish` | `(Sender: TObject)` | Disparado ao concluir a última etapa (`NextStep` / `CompleteCurrentStep`). |
| `AddStep(...)` | `function AddStep(ATitle, ADescription, AIcon, AOptional, ABadgeText, AState): TFluiStepperItem` | Adiciona uma nova etapa de forma fluente em runtime. |
| `NextStep` / `PrevStep` | `function NextStep: Boolean` / `function PrevStep: Boolean` | Avança ou retrocede uma etapa (dispara `OnFinish` ao avançar na última). |
| `GoToStep(Index)` | `function GoToStep(AIndex: Integer): Boolean` | Navega diretamente para o índice especificado. |
| `CompleteCurrentStep` | `procedure CompleteCurrentStep` | Marca a etapa atual como concluída e avança para a próxima. |
| `SetStepError(Idx, Flag)` | `procedure SetStepError(AIndex: Integer; AIsError: Boolean = True)` | Ativa ou remove o estado de erro `ssError` em uma etapa. |
| `SetStepLoading(Idx, Flag)` | `procedure SetStepLoading(AIndex: Integer; AIsLoading: Boolean = True)` | Ativa ou remove o spinner animado 60fps `ssLoading` em uma etapa. |
| `Reset` | `procedure Reset` | Restaura todas as etapas para `ssAuto` e retorna para o índice `0`. |
| `IsFirstStep` / `IsLastStep` | `function IsFirstStep: Boolean` / `function IsLastStep: Boolean` | Verifica se o assistente está na primeira ou última etapa. |
| `ProgressPercent` | `function ProgressPercent: Integer` | Retorna o percentual concluído (`0` a `100`). |

---

## 🧩 Tipos e Enumeradores

```pascal
type
  TFluiStepState = (
    ssAuto,        // Resolvido automaticamente via ActiveStepIndex
    ssPending,     // Etapa pendente
    ssActive,      // Etapa ativa atual
    ssCompleted,   // Etapa concluída (exibe checkmark automaticamente)
    ssError,       // Etapa com erro (destaque em ErrorColor e ícone X)
    ssLoading      // Etapa em processamento (spinner rotativo 60fps)
  );

  TFluiStepIcon = (
    siNumber, siUser, siMail, siLock, siCreditCard,
    siCheck, siSettings, siFile, siTruck, siRocket, siStar
  );

  TFluiStepperOrientation = (soHorizontal, soVertical);

  TFluiStepperStyle = (
    stDefault, stCirclesOnly, stProgressBar, stCards, stDots
  );
```

---

## 💻 Exemplo de Uso via Código

```pascal
uses
  FluiStepper4D;

procedure TFormPrincipal.ConfigurarAssistente;
begin
  FluiStepper.Style := stDefault;
  FluiStepper.Orientation := soHorizontal;
  FluiStepper.IndicatorSize := 34;
  FluiStepper.ConnectorThickness := 2.5;
  FluiStepper.AnimateTransitions := True;

  FluiStepper.AddStep('Conta', 'Dados de acesso e perfil', siUser);
  FluiStepper.AddStep('Endereço', 'Local de entrega ou faturamento', siTruck, True);
  FluiStepper.AddStep('Pagamento', 'Cartão ou PIX instantâneo', siCreditCard);
  FluiStepper.AddStep('Confirmação', 'Revisão final do pedido', siCheck);

  FluiStepper.ActiveStepIndex := 0;
end;
```

---

## 🖥️ Projeto Demo

O repositório inclui um projeto de demonstração completo na pasta [`demo/`](demo/):

- **Painel de Propriedades ao Vivo:** altere `Style`, `Orientation`, `IndicatorSize`, `ConnectorThickness`, `AllowClickNavigation`, `AllowJumpAhead`, `AnimateTransitions` e todas as 4 cores semânticas em tempo real.
- **3 Cartões de Vitrine:** Assistente Interativo com 4 etapas e botões *Anterior* / *Próximo* / *Finalizar*, vitrine horizontal (`stProgressBar` Checkout + `stCards` Onboarding) e linha do tempo vertical (`soVertical` com `Completed`, `Loading` 60fps, `Error` e `Optional`) acompanhada dos estilos compactos `stCirclesOnly` e `stDots`.
- **Fonte Google Sans & Logo FLUI Embutida:** carrega `Google Sans` privadamente em runtime e embute `assets\FLUI-logo.png` via `FLUI_LOGO` RCDATA.

---

## 🛠️ Tecnologias e Requisitos

- **Embarcadero Delphi:** Compatível com Delphi XE até Delphi 12 Athens (validado em Delphi 10.3 Rio `dcc32 -H+ -W+` com zero erros, zero warnings e zero hints).
- **Framework:** VCL (Visual Component Library).
- **Bibliotecas Requeridas:** `rtl`, `vcl`, `vclimg`, `Winapi.GDIPAPI`, `Winapi.GDIPOBJ` (GDI+ nativo do Windows).

---

## 📄 Licença

Este projeto é disponibilizado sob a licença **MIT**. Sinta-se livre para usar, estudar, modificar e distribuir em seus projetos pessoais e comerciais.
