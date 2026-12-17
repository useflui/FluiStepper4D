object FormDemo: TFormDemo
  Left = 0
  Top = 0
  Caption = 'FluiStepper4D - Demonstra'#231#227'o Interativa'
  ClientHeight = 820
  ClientWidth = 1280
  Color = clWhite
  DoubleBuffered = True
  Font.Charset = DEFAULT_CHARSET
  Font.Color = 1775640
  Font.Height = -12
  Font.Name = 'Google Sans'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 15
  object imgFlui: TImage
    Left = 16
    Top = 10
    Width = 148
    Height = 64
    Center = True
    Proportional = True
  end
  object lbTitleSettings: TLabel
    Left = 172
    Top = 27
    Width = 186
    Height = 26
    Caption = 'Configura'#231#245'es | Props'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = 1775640
    Font.Height = -18
    Font.Name = 'Google Sans'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object pnlPreviewContainer: TPanel
    Left = 378
    Top = 0
    Width = 902
    Height = 820
    Anchors = [akLeft, akTop, akRight, akBottom]
    BevelOuter = bvNone
    Color = 16119028
    ParentBackground = False
    TabOrder = 0
    object pnlHeroCard: TPanel
      Left = 20
      Top = 16
      Width = 862
      Height = 248
      BevelKind = bkFlat
      BevelOuter = bvNone
      Color = clWhite
      ParentBackground = False
      TabOrder = 0
      object lbHeroTitle: TLabel
        Left = 18
        Top = 14
        Width = 340
        Height = 20
        Caption = 'Assistente Interativo ao Vivo (TFluiStepper)'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 1775640
        Font.Height = -14
        Font.Name = 'Google Sans'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object lbHeroProgress: TLabel
        Left = 700
        Top = 16
        Width = 144
        Height = 17
        Alignment = taRightJustify
        AutoSize = False
        Caption = 'Progresso: 25%'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 15426341
        Font.Height = -12
        Font.Name = 'Google Sans'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object pnlStepStatus: TPanel
        Left = 18
        Top = 160
        Width = 826
        Height = 46
        BevelKind = bkFlat
        BevelOuter = bvNone
        Color = 16448250
        ParentBackground = False
        TabOrder = 0
        object lbStepStatusTitle: TLabel
          Left = 14
          Top = 4
          Width = 796
          Height = 20
          AutoSize = False
          Caption = 'Etapa 2 de 4: Endere'#231'o'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 1775640
          Font.Height = -12
          Font.Name = 'Google Sans'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object lbStepStatusDesc: TLabel
          Left = 14
          Top = 24
          Width = 796
          Height = 18
          AutoSize = False
          Caption = 'Local de entrega ou faturamento'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 8024433
          Font.Height = -11
          Font.Name = 'Google Sans'
          Font.Style = []
          ParentFont = False
          WordWrap = True
        end
      end
      object btnPrevStep: TButton
        Left = 18
        Top = 212
        Width = 110
        Height = 28
        Caption = 'Anterior'
        TabOrder = 2
        OnClick = btnPrevStepClick
      end
      object btnNextStep: TButton
        Left = 724
        Top = 212
        Width = 120
        Height = 28
        Caption = 'Pr'#243'ximo'
        TabOrder = 1
        OnClick = btnNextStepClick
      end
      object lbWizardHint: TLabel
        Left = 142
        Top = 218
        Width = 560
        Height = 15
        Alignment = taCenter
        AutoSize = False
        Caption = 'Clique em etapas conclu'#237'das ou use as setas do teclado para navegar.'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 8024433
        Font.Height = -11
        Font.Name = 'Google Sans'
        Font.Style = []
        ParentFont = False
      end
    end
    object pnlHorizontalCard: TPanel
      Left = 20
      Top = 278
      Width = 862
      Height = 248
      BevelKind = bkFlat
      BevelOuter = bvNone
      Color = clWhite
      ParentBackground = False
      TabOrder = 1
      object lbHorizTitle: TLabel
        Left = 18
        Top = 12
        Width = 560
        Height = 20
        Caption = 'Estilos Horizontais (stProgressBar Checkout '#8226' stCards Onboarding)'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 1775640
        Font.Height = -13
        Font.Name = 'Google Sans'
        Font.Style = [fsBold]
        ParentFont = False
      end
    end
    object pnlVerticalCard: TPanel
      Left = 20
      Top = 540
      Width = 862
      Height = 264
      BevelKind = bkFlat
      BevelOuter = bvNone
      Color = clWhite
      ParentBackground = False
      TabOrder = 2
      object lbVertTitle: TLabel
        Left = 18
        Top = 12
        Width = 640
        Height = 20
        Caption = 'Linha do Tempo Vertical (soVertical) && Estilos Compactos (stCirclesOnly '#8226' stDots)'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 1775640
        Font.Height = -13
        Font.Name = 'Google Sans'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object lbCompactLabel: TLabel
        Left = 490
        Top = 42
        Width = 220
        Height = 15
        Caption = 'stCirclesOnly (Inline Compacto)'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 8024433
        Font.Height = -11
        Font.Name = 'Google Sans'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object lbDotsLabel: TLabel
        Left = 490
        Top = 146
        Width = 220
        Height = 15
        Caption = 'stDots (Indicador Minimalista)'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 8024433
        Font.Height = -11
        Font.Name = 'Google Sans'
        Font.Style = [fsBold]
        ParentFont = False
      end
    end
  end
  object ScrollBox1: TScrollBox
    Left = 0
    Top = 82
    Width = 376
    Height = 738
    Anchors = [akLeft, akTop, akBottom]
    BevelInner = bvNone
    BevelOuter = bvNone
    BorderStyle = bsNone
    Color = clWhite
    ParentColor = False
    TabOrder = 1
    object gbStyleOrient: TGroupBox
      Left = 14
      Top = 6
      Width = 344
      Height = 258
      Caption = ' Estilo e Orienta'#231#227'o '
      TabOrder = 0
      object lbStyle: TLabel
        Left = 14
        Top = 22
        Width = 86
        Height = 15
        Caption = 'Estilo Visual:'
      end
      object lbOrientation: TLabel
        Left = 180
        Top = 22
        Width = 76
        Height = 15
        Caption = 'Orienta'#231#227'o:'
      end
      object lbIndicatorSize: TLabel
        Left = 14
        Top = 74
        Width = 178
        Height = 15
        Caption = 'Tamanho do Indicador: 34 px'
      end
      object lbConnectorThick: TLabel
        Left = 14
        Top = 126
        Width = 188
        Height = 15
        Caption = 'Espessura do Conector: 2,5 px'
      end
      object cbbStyle: TComboBox
        Left = 14
        Top = 40
        Width = 154
        Height = 23
        Style = csDropDownList
        TabOrder = 0
        OnChange = LiveConfigChange
        Items.Strings = (
          'stDefault'
          'stCirclesOnly'
          'stProgressBar'
          'stCards'
          'stDots')
      end
      object cbbOrientation: TComboBox
        Left = 180
        Top = 40
        Width = 150
        Height = 23
        Style = csDropDownList
        TabOrder = 1
        OnChange = LiveConfigChange
        Items.Strings = (
          'Horizontal'
          'Vertical')
      end
      object tbarIndicatorSize: TTrackBar
        Left = 10
        Top = 94
        Width = 322
        Height = 28
        Frequency = 4
        Max = 52
        Min = 24
        Position = 34
        TabOrder = 2
        OnChange = LiveConfigChange
      end
      object tbarConnectorThick: TTrackBar
        Left = 10
        Top = 146
        Width = 322
        Height = 28
        Frequency = 5
        Max = 60
        Min = 10
        Position = 25
        TabOrder = 3
        OnChange = LiveConfigChange
      end
      object chkAllowClick: TCheckBox
        Left = 14
        Top = 180
        Width = 310
        Height = 17
        Caption = 'Navega'#231#227'o por Clique (AllowClickNavigation)'
        Checked = True
        State = cbChecked
        TabOrder = 4
        OnClick = LiveConfigChange
      end
      object chkAllowJumpAhead: TCheckBox
        Left = 14
        Top = 204
        Width = 310
        Height = 17
        Caption = 'Permitir Pular Etapas (AllowJumpAhead)'
        TabOrder = 5
        OnClick = LiveConfigChange
      end
      object chkAnimate: TCheckBox
        Left = 14
        Top = 228
        Width = 310
        Height = 17
        Caption = 'Anima'#231#245'es e Spinner 60fps (AnimateTransitions)'
        Checked = True
        State = cbChecked
        TabOrder = 6
        OnClick = LiveConfigChange
      end
    end
    object gbColors: TGroupBox
      Left = 14
      Top = 272
      Width = 344
      Height = 136
      Caption = ' Cores do Componente '
      TabOrder = 1
      object lbActiveColor: TLabel
        Left = 14
        Top = 22
        Width = 108
        Height = 15
        Caption = 'Ativa (ActiveColor):'
      end
      object lbCompletedColor: TLabel
        Left = 180
        Top = 22
        Width = 138
        Height = 15
        Caption = 'Conclu'#237'da (Completed):'
      end
      object lbPendingColor: TLabel
        Left = 14
        Top = 74
        Width = 128
        Height = 15
        Caption = 'Pendente (Pending):'
      end
      object lbErrorColor: TLabel
        Left = 180
        Top = 74
        Width = 112
        Height = 15
        Caption = 'Erro (ErrorColor):'
      end
      object cbActiveColor: TColorBox
        Left = 14
        Top = 40
        Width = 154
        Height = 22
        Style = [cbStandardColors, cbExtendedColors, cbCustomColor]
        TabOrder = 0
        OnChange = ColorConfigChange
      end
      object cbCompletedColor: TColorBox
        Left = 180
        Top = 40
        Width = 150
        Height = 22
        Style = [cbStandardColors, cbExtendedColors, cbCustomColor]
        TabOrder = 1
        OnChange = ColorConfigChange
      end
      object cbPendingColor: TColorBox
        Left = 14
        Top = 92
        Width = 154
        Height = 22
        Style = [cbStandardColors, cbExtendedColors, cbCustomColor]
        TabOrder = 2
        OnChange = ColorConfigChange
      end
      object cbErrorColor: TColorBox
        Left = 180
        Top = 92
        Width = 150
        Height = 22
        Style = [cbStandardColors, cbExtendedColors, cbCustomColor]
        TabOrder = 3
        OnChange = ColorConfigChange
      end
    end
    object gbActions: TGroupBox
      Left = 14
      Top = 416
      Width = 344
      Height = 142
      Caption = ' A'#231#245'es R'#225'pidas '
      TabOrder = 2
      object btnToggleError: TButton
        Left = 14
        Top = 24
        Width = 316
        Height = 30
        Caption = 'Alternar Erro na Etapa Atual'
        TabOrder = 0
        OnClick = btnToggleErrorClick
      end
      object btnToggleLoading: TButton
        Left = 14
        Top = 60
        Width = 316
        Height = 30
        Caption = 'Alternar Loading na Etapa Atual'
        TabOrder = 1
        OnClick = btnToggleLoadingClick
      end
      object btnAddStep: TButton
        Left = 14
        Top = 98
        Width = 154
        Height = 30
        Caption = 'Adicionar Etapa'
        TabOrder = 2
        OnClick = btnAddStepClick
      end
      object btnReset: TButton
        Left = 176
        Top = 98
        Width = 154
        Height = 30
        Caption = 'Reiniciar'
        TabOrder = 3
        OnClick = btnResetClick
      end
    end
    object gbEventLog: TGroupBox
      Left = 14
      Top = 566
      Width = 344
      Height = 112
      Caption = ' Log de Eventos (Ao Vivo) '
      TabOrder = 3
      object lbEventStatus: TLabel
        Left = 14
        Top = 22
        Width = 316
        Height = 78
        AutoSize = False
        Caption = 'Aguardando intera'#231#227'o com o componente...'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 15426341
        Font.Height = -11
        Font.Name = 'Google Sans'
        Font.Style = [fsBold]
        ParentFont = False
        WordWrap = True
      end
    end
  end
end
