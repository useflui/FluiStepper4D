unit UFormDemo;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Classes,
  System.UITypes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Vcl.ComCtrls,
  Vcl.Imaging.pngimage,
  FluiStepper4D;

type
  TFormDemo = class(TForm)
    imgFlui: TImage;
    lbTitleSettings: TLabel;
    pnlPreviewContainer: TPanel;
    pnlHeroCard: TPanel;
    lbHeroTitle: TLabel;
    lbHeroProgress: TLabel;
    pnlStepStatus: TPanel;
    lbStepStatusTitle: TLabel;
    lbStepStatusDesc: TLabel;
    btnPrevStep: TButton;
    btnNextStep: TButton;
    lbWizardHint: TLabel;
    pnlHorizontalCard: TPanel;
    lbHorizTitle: TLabel;
    pnlVerticalCard: TPanel;
    lbVertTitle: TLabel;
    lbCompactLabel: TLabel;
    lbDotsLabel: TLabel;
    ScrollBox1: TScrollBox;
    gbStyleOrient: TGroupBox;
    lbStyle: TLabel;
    lbOrientation: TLabel;
    lbIndicatorSize: TLabel;
    lbConnectorThick: TLabel;
    cbbStyle: TComboBox;
    cbbOrientation: TComboBox;
    tbarIndicatorSize: TTrackBar;
    tbarConnectorThick: TTrackBar;
    chkAllowClick: TCheckBox;
    chkAllowJumpAhead: TCheckBox;
    chkAnimate: TCheckBox;
    gbColors: TGroupBox;
    lbActiveColor: TLabel;
    lbCompletedColor: TLabel;
    lbPendingColor: TLabel;
    lbErrorColor: TLabel;
    cbActiveColor: TColorBox;
    cbCompletedColor: TColorBox;
    cbPendingColor: TColorBox;
    cbErrorColor: TColorBox;
    gbActions: TGroupBox;
    btnToggleError: TButton;
    btnToggleLoading: TButton;
    btnAddStep: TButton;
    btnReset: TButton;
    gbEventLog: TGroupBox;
    lbEventStatus: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure LiveConfigChange(Sender: TObject);
    procedure ColorConfigChange(Sender: TObject);
    procedure btnPrevStepClick(Sender: TObject);
    procedure btnNextStepClick(Sender: TObject);
    procedure btnToggleErrorClick(Sender: TObject);
    procedure btnToggleLoadingClick(Sender: TObject);
    procedure btnAddStepClick(Sender: TObject);
    procedure btnResetClick(Sender: TObject);
  private
    FLoadedFontPath: string;
    FUpdatingUI: Boolean;
    FHeroStepper: TFluiStepper;
    FProgressStepper: TFluiStepper;
    FCardsStepper: TFluiStepper;
    FVerticalStepper: TFluiStepper;
    FCirclesStepper: TFluiStepper;
    FDotsStepper: TFluiStepper;

    procedure RegisterGoogleSansFont;
    procedure UnregisterGoogleSansFont;
    procedure LoadFluiLogo;
    procedure AddHorizontalDivider(AParent: TWinControl; ALeft, ATop, AWidth: Integer);
    procedure AddVerticalDivider(AParent: TWinControl; ALeft, ATop, AHeight: Integer);
    procedure BuildHeroWizard;
    procedure BuildHorizontalShowcases;
    procedure BuildVerticalAndCompactShowcases;
    procedure UpdateHeroLayoutForOrientation;
    procedure UpdateWizardStatusPanel;
    procedure SyncControlsFromHero;
    procedure LogEvent(const AMessage: string);

    procedure HandleStepChanging(Sender: TObject; OldIndex, NewIndex: Integer;
      var AllowChange: Boolean);
    procedure HandleStepChange(Sender: TObject; StepIndex: Integer);
    procedure HandleStepClick(Sender: TObject; StepIndex: Integer);
    procedure HandleFinish(Sender: TObject);
    procedure HandleShowcaseStepChange(Sender: TObject; StepIndex: Integer);
  end;

var
  FormDemo: TFormDemo;

implementation

{$R *.dfm}

const
  FLUI_FR_PRIVATE = $10;

procedure TFormDemo.RegisterGoogleSansFont;
var
  LBaseDir: string;
  LCandidates: array[0..3] of string;
  I: Integer;
begin
  FLoadedFontPath := '';
  LBaseDir := ExtractFilePath(ParamStr(0));
  LCandidates[0] := LBaseDir + 'fonts-style\GoogleSans-VariableFont_GRAD,opsz,wght.ttf';
  LCandidates[1] := LBaseDir + '..\fonts-style\GoogleSans-VariableFont_GRAD,opsz,wght.ttf';
  LCandidates[2] := LBaseDir + '..\..\fonts-style\GoogleSans-VariableFont_GRAD,opsz,wght.ttf';
  LCandidates[3] := LBaseDir + '..\..\..\fonts-style\GoogleSans-VariableFont_GRAD,opsz,wght.ttf';

  for I := Low(LCandidates) to High(LCandidates) do
  begin
    if FileExists(LCandidates[I]) then
    begin
      if AddFontResourceEx(PChar(LCandidates[I]), FLUI_FR_PRIVATE, nil) > 0 then
      begin
        FLoadedFontPath := LCandidates[I];
        Font.Name := 'Google Sans';
        lbTitleSettings.Font.Name := 'Google Sans';
      end;
      Break;
    end;
  end;
end;

procedure TFormDemo.UnregisterGoogleSansFont;
begin
  if FLoadedFontPath <> '' then
  begin
    RemoveFontResourceEx(PChar(FLoadedFontPath), FLUI_FR_PRIVATE, nil);
    FLoadedFontPath := '';
  end;
end;

procedure TFormDemo.LoadFluiLogo;
var
  LStream: TResourceStream;
  LPng: TPngImage;
  LBaseDir: string;
  LCandidates: array[0..3] of string;
  I: Integer;
begin
  if FindResource(HInstance, 'FLUI_LOGO', RT_RCDATA) <> 0 then
  begin
    LStream := TResourceStream.Create(HInstance, 'FLUI_LOGO', RT_RCDATA);
    try
      LPng := TPngImage.Create;
      try
        LPng.LoadFromStream(LStream);
        imgFlui.Picture.Assign(LPng);
        Exit;
      finally
        LPng.Free;
      end;
    finally
      LStream.Free;
    end;
  end;

  LBaseDir := ExtractFilePath(ParamStr(0));
  LCandidates[0] := LBaseDir + 'assets\FLUI-logo.png';
  LCandidates[1] := LBaseDir + '..\assets\FLUI-logo.png';
  LCandidates[2] := LBaseDir + '..\..\assets\FLUI-logo.png';
  LCandidates[3] := LBaseDir + '..\..\..\assets\FLUI-logo.png';

  for I := Low(LCandidates) to High(LCandidates) do
  begin
    if FileExists(LCandidates[I]) then
    begin
      imgFlui.Picture.LoadFromFile(LCandidates[I]);
      Exit;
    end;
  end;
end;

procedure TFormDemo.AddHorizontalDivider(AParent: TWinControl; ALeft, ATop, AWidth: Integer);
var
  LShape: TShape;
begin
  LShape := TShape.Create(Self);
  LShape.Parent := AParent;
  LShape.SetBounds(ALeft, ATop, AWidth, 1);
  LShape.Brush.Color := FLUI_ZINC_200;
  LShape.Pen.Color := FLUI_ZINC_200;
end;

procedure TFormDemo.AddVerticalDivider(AParent: TWinControl; ALeft, ATop, AHeight: Integer);
var
  LShape: TShape;
begin
  LShape := TShape.Create(Self);
  LShape.Parent := AParent;
  LShape.SetBounds(ALeft, ATop, 1, AHeight);
  LShape.Brush.Color := FLUI_ZINC_200;
  LShape.Pen.Color := FLUI_ZINC_200;
end;

procedure TFormDemo.FormCreate(Sender: TObject);
begin
  RegisterGoogleSansFont;
  LoadFluiLogo;

  FUpdatingUI := True;
  try
    BuildHeroWizard;
    BuildHorizontalShowcases;
    BuildVerticalAndCompactShowcases;
    SyncControlsFromHero;
    UpdateWizardStatusPanel;
  finally
    FUpdatingUI := False;
  end;
end;

procedure TFormDemo.FormDestroy(Sender: TObject);
begin
  UnregisterGoogleSansFont;
end;

procedure TFormDemo.BuildHeroWizard;
begin
  FHeroStepper := TFluiStepper.Create(Self);
  FHeroStepper.Parent := pnlHeroCard;
  FHeroStepper.SetBounds(18, 42, 826, 114);
  FHeroStepper.Color := clWhite;
  FHeroStepper.Font.Name := 'Google Sans';
  FHeroStepper.Style := stDefault;
  FHeroStepper.Orientation := soHorizontal;
  FHeroStepper.IndicatorSize := 34;
  FHeroStepper.ConnectorThickness := 2.5;
  FHeroStepper.AllowClickNavigation := True;
  FHeroStepper.AllowJumpAhead := False;
  FHeroStepper.AnimateTransitions := True;

  FHeroStepper.AddStep('Conta', 'Dados de acesso e perfil', siUser);
  FHeroStepper.AddStep('Endereço', 'Local de entrega ou faturamento', siTruck, True);
  FHeroStepper.AddStep('Pagamento', 'Cartão ou PIX instantâneo', siCreditCard);
  FHeroStepper.AddStep('Confirmação', 'Revisão final do pedido', siCheck);
  FHeroStepper.ActiveStepIndex := 1;

  FHeroStepper.OnStepChanging := HandleStepChanging;
  FHeroStepper.OnStepChange := HandleStepChange;
  FHeroStepper.OnStepClick := HandleStepClick;
  FHeroStepper.OnFinish := HandleFinish;

  LogEvent('Pronto! Interaja com o Assistente ou personalize propriedades à esquerda.');
end;

procedure TFormDemo.BuildHorizontalShowcases;
begin
  // 1. stProgressBar — Checkout
  FProgressStepper := TFluiStepper.Create(Self);
  FProgressStepper.Parent := pnlHorizontalCard;
  FProgressStepper.SetBounds(18, 40, 826, 86);
  FProgressStepper.Color := clWhite;
  FProgressStepper.Font.Name := 'Google Sans';
  FProgressStepper.Style := stProgressBar;
  FProgressStepper.Orientation := soHorizontal;
  FProgressStepper.AllowJumpAhead := True;
  FProgressStepper.AddStep('Carrinho', '3 itens selecionados');
  FProgressStepper.AddStep('Entrega', 'Frete expresso 24h');
  FProgressStepper.AddStep('Pagamento', 'Confirmando cartão');
  FProgressStepper.AddStep('Resumo', 'Comprovante fiscal', siFile, True);
  FProgressStepper.ActiveStepIndex := 2;
  FProgressStepper.OnStepChange := HandleShowcaseStepChange;

  AddHorizontalDivider(pnlHorizontalCard, 18, 134, 826);

  // 2. stCards — Onboarding
  FCardsStepper := TFluiStepper.Create(Self);
  FCardsStepper.Parent := pnlHorizontalCard;
  FCardsStepper.SetBounds(18, 146, 826, 86);
  FCardsStepper.Color := clWhite;
  FCardsStepper.Font.Name := 'Google Sans';
  FCardsStepper.Style := stCards;
  FCardsStepper.Orientation := soHorizontal;
  FCardsStepper.Rounding := 10;
  FCardsStepper.AllowJumpAhead := True;
  FCardsStepper.AddStep('Perfil', 'Conta verificada', siUser, False, 'Concluído');
  FCardsStepper.AddStep('Equipe', 'Convide colaboradores', siSettings, False, 'Ativo');
  FCardsStepper.AddStep('Lançamento', 'Publicar workspace', siRocket, False, 'Pendente');
  FCardsStepper.ActiveStepIndex := 1;
  FCardsStepper.OnStepChange := HandleShowcaseStepChange;
end;

procedure TFormDemo.BuildVerticalAndCompactShowcases;
begin
  // Left: Vertical Timeline Showcase (Deployment / Order Tracking)
  FVerticalStepper := TFluiStepper.Create(Self);
  FVerticalStepper.Parent := pnlVerticalCard;
  FVerticalStepper.SetBounds(18, 40, 444, 212);
  FVerticalStepper.Color := clWhite;
  FVerticalStepper.Font.Name := 'Google Sans';
  FVerticalStepper.Orientation := soVertical;
  FVerticalStepper.Style := stDefault;
  FVerticalStepper.IndicatorSize := 32;
  FVerticalStepper.AllowJumpAhead := True;
  FVerticalStepper.AddStep('Pedido Confirmado', 'Pagamento aprovado às 14:22 via PIX', siCheck, False, 'Concluído', ssCompleted);
  FVerticalStepper.AddStep('Compilando Artefatos CI/CD', 'Executando build e testes automatizados...', siSettings, False, 'Processando', ssLoading);
  FVerticalStepper.AddStep('Validação de Segurança', 'Certificado SSL expirado — ação necessária', siLock, False, 'Falha', ssError);
  FVerticalStepper.AddStep('Publicação em Produção', 'Deploy automático após aprovação final', siRocket, True, '', ssPending);
  FVerticalStepper.ActiveStepIndex := 1;
  FVerticalStepper.OnStepChange := HandleShowcaseStepChange;

  AddVerticalDivider(pnlVerticalCard, 474, 42, 208);

  // Right Top: stCirclesOnly Compact Inline
  FCirclesStepper := TFluiStepper.Create(Self);
  FCirclesStepper.Parent := pnlVerticalCard;
  FCirclesStepper.SetBounds(490, 64, 354, 52);
  FCirclesStepper.Color := clWhite;
  FCirclesStepper.Font.Name := 'Google Sans';
  FCirclesStepper.Style := stCirclesOnly;
  FCirclesStepper.Orientation := soHorizontal;
  FCirclesStepper.IndicatorSize := 28;
  FCirclesStepper.AllowJumpAhead := True;
  FCirclesStepper.AddStep('Dados', '', siUser);
  FCirclesStepper.AddStep('Revisão', '', siMail);
  FCirclesStepper.AddStep('Envio', '', siStar);
  FCirclesStepper.ActiveStepIndex := 1;
  FCirclesStepper.OnStepChange := HandleShowcaseStepChange;

  AddHorizontalDivider(pnlVerticalCard, 490, 132, 354);

  // Right Bottom: stDots Minimalist
  FDotsStepper := TFluiStepper.Create(Self);
  FDotsStepper.Parent := pnlVerticalCard;
  FDotsStepper.SetBounds(490, 170, 354, 68);
  FDotsStepper.Color := clWhite;
  FDotsStepper.Font.Name := 'Google Sans';
  FDotsStepper.Style := stDots;
  FDotsStepper.Orientation := soHorizontal;
  FDotsStepper.AllowJumpAhead := True;
  FDotsStepper.AddStep('Boas-vindas');
  FDotsStepper.AddStep('Preferências');
  FDotsStepper.AddStep('Integrações');
  FDotsStepper.AddStep('Pronto!');
  FDotsStepper.ActiveStepIndex := 1;
  FDotsStepper.OnStepChange := HandleShowcaseStepChange;
end;

procedure TFormDemo.UpdateHeroLayoutForOrientation;
begin
  if FHeroStepper = nil then
    Exit;

  if FHeroStepper.Orientation = soHorizontal then
  begin
    FHeroStepper.SetBounds(18, 42, 826, 114);
    pnlStepStatus.SetBounds(18, 160, 826, 46);
    lbStepStatusTitle.Width := 796;
    lbStepStatusDesc.Width := 796;
    btnPrevStep.SetBounds(18, 212, 110, 28);
    btnNextStep.SetBounds(724, 212, 120, 28);
    lbWizardHint.Visible := True;
  end
  else
  begin
    FHeroStepper.SetBounds(18, 44, 380, 192);
    pnlStepStatus.SetBounds(412, 52, 432, 134);
    lbStepStatusTitle.Width := 404;
    lbStepStatusDesc.Width := 404;
    btnPrevStep.SetBounds(412, 202, 116, 30);
    btnNextStep.SetBounds(720, 202, 124, 30);
    lbWizardHint.Visible := False;
  end;
end;

procedure TFormDemo.UpdateWizardStatusPanel;
var
  LStep: TFluiStepperItem;
  LStateText: string;
begin
  if (FHeroStepper = nil) or (FHeroStepper.Steps.Count = 0) then
    Exit;

  LStep := FHeroStepper.Steps[FHeroStepper.ActiveStepIndex];
  case LStep.State of
    ssError: LStateText := ' • [ERRO]';
    ssLoading: LStateText := ' • [CARREGANDO...]';
    ssCompleted: LStateText := ' • [CONCLUÍDO]';
  else
    LStateText := '';
  end;

  lbHeroProgress.Caption := Format('Progresso: %d%%', [FHeroStepper.ProgressPercent]);
  lbStepStatusTitle.Caption := Format('Etapa %d de %d: %s%s', [
    FHeroStepper.ActiveStepIndex + 1,
    FHeroStepper.Steps.Count,
    LStep.Title,
    LStateText
  ]);
  if LStep.Description <> '' then
    lbStepStatusDesc.Caption := LStep.Description
  else
    lbStepStatusDesc.Caption := 'Clique em "Próximo" para avançar ou teste estados de erro e carregamento.';

  btnPrevStep.Enabled := not FHeroStepper.IsFirstStep;
  if FHeroStepper.IsLastStep then
    btnNextStep.Caption := 'Finalizar'
  else
    btnNextStep.Caption := 'Próximo';
end;

procedure TFormDemo.SyncControlsFromHero;
begin
  if FHeroStepper = nil then
    Exit;

  cbbStyle.ItemIndex := Ord(FHeroStepper.Style);
  cbbOrientation.ItemIndex := Ord(FHeroStepper.Orientation);
  tbarIndicatorSize.Position := FHeroStepper.IndicatorSize;
  lbIndicatorSize.Caption := Format('Tamanho do Indicador: %d px', [FHeroStepper.IndicatorSize]);
  tbarConnectorThick.Position := Round(FHeroStepper.ConnectorThickness * 10);
  lbConnectorThick.Caption := Format('Espessura do Conector: %.1f px', [FHeroStepper.ConnectorThickness]);

  chkAllowClick.Checked := FHeroStepper.AllowClickNavigation;
  chkAllowJumpAhead.Checked := FHeroStepper.AllowJumpAhead;
  chkAnimate.Checked := FHeroStepper.AnimateTransitions;

  cbActiveColor.Selected := FHeroStepper.ActiveColor;
  cbCompletedColor.Selected := FHeroStepper.CompletedColor;
  cbPendingColor.Selected := FHeroStepper.PendingColor;
  cbErrorColor.Selected := FHeroStepper.ErrorColor;
end;

procedure TFormDemo.LogEvent(const AMessage: string);
begin
  lbEventStatus.Caption := Format('[%s] %s', [FormatDateTime('hh:nn:ss', Now), AMessage]);
end;

procedure TFormDemo.LiveConfigChange(Sender: TObject);
var
  LThick: Single;
begin
  if FUpdatingUI or (FHeroStepper = nil) then
    Exit;

  FUpdatingUI := True;
  try
    if cbbStyle.ItemIndex >= 0 then
      FHeroStepper.Style := TFluiStepperStyle(cbbStyle.ItemIndex);
    if cbbOrientation.ItemIndex >= 0 then
    begin
      FHeroStepper.Orientation := TFluiStepperOrientation(cbbOrientation.ItemIndex);
      UpdateHeroLayoutForOrientation;
    end;

    FHeroStepper.IndicatorSize := tbarIndicatorSize.Position;
    lbIndicatorSize.Caption := Format('Tamanho do Indicador: %d px', [tbarIndicatorSize.Position]);

    LThick := tbarConnectorThick.Position / 10.0;
    FHeroStepper.ConnectorThickness := LThick;
    lbConnectorThick.Caption := Format('Espessura do Conector: %.1f px', [LThick]);

    FHeroStepper.AllowClickNavigation := chkAllowClick.Checked;
    FHeroStepper.AllowJumpAhead := chkAllowJumpAhead.Checked;
    FHeroStepper.AnimateTransitions := chkAnimate.Checked;
  finally
    FUpdatingUI := False;
  end;
end;

procedure TFormDemo.ColorConfigChange(Sender: TObject);
begin
  if FUpdatingUI or (FHeroStepper = nil) then
    Exit;

  FHeroStepper.ActiveColor := cbActiveColor.Selected;
  FHeroStepper.CompletedColor := cbCompletedColor.Selected;
  FHeroStepper.PendingColor := cbPendingColor.Selected;
  FHeroStepper.ErrorColor := cbErrorColor.Selected;
  LogEvent('Paleta de cores do Assistente atualizada ao vivo.');
end;

procedure TFormDemo.btnPrevStepClick(Sender: TObject);
begin
  if Assigned(FHeroStepper) then
  begin
    FHeroStepper.PrevStep;
    UpdateWizardStatusPanel;
  end;
end;

procedure TFormDemo.btnNextStepClick(Sender: TObject);
begin
  if Assigned(FHeroStepper) then
  begin
    FHeroStepper.NextStep;
    UpdateWizardStatusPanel;
  end;
end;

procedure TFormDemo.btnToggleErrorClick(Sender: TObject);
var
  LIdx: Integer;
  LIsErr: Boolean;
begin
  if (FHeroStepper = nil) or (FHeroStepper.Steps.Count = 0) then
    Exit;

  LIdx := FHeroStepper.ActiveStepIndex;
  LIsErr := FHeroStepper.Steps[LIdx].State = ssError;
  FHeroStepper.SetStepError(LIdx, not LIsErr);
  UpdateWizardStatusPanel;
  if not LIsErr then
    LogEvent(Format('Estado ssError ativado na etapa %d ("%s").', [LIdx + 1, FHeroStepper.Steps[LIdx].Title]))
  else
    LogEvent(Format('Estado ssError removido da etapa %d.', [LIdx + 1]));
end;

procedure TFormDemo.btnToggleLoadingClick(Sender: TObject);
var
  LIdx: Integer;
  LIsLoad: Boolean;
begin
  if (FHeroStepper = nil) or (FHeroStepper.Steps.Count = 0) then
    Exit;

  LIdx := FHeroStepper.ActiveStepIndex;
  LIsLoad := FHeroStepper.Steps[LIdx].State = ssLoading;
  FHeroStepper.SetStepLoading(LIdx, not LIsLoad);
  UpdateWizardStatusPanel;
  if not LIsLoad then
    LogEvent(Format('Spinner 60fps (ssLoading) ativado na etapa %d.', [LIdx + 1]))
  else
    LogEvent(Format('Spinner 60fps desativado na etapa %d.', [LIdx + 1]));
end;

procedure TFormDemo.btnAddStepClick(Sender: TObject);
var
  LNum: Integer;
begin
  if FHeroStepper = nil then
    Exit;

  if FHeroStepper.Steps.Count >= 6 then
  begin
    LogEvent('Limite visual de 6 etapas no Assistente atingido.');
    Exit;
  end;

  LNum := FHeroStepper.Steps.Count + 1;
  FHeroStepper.AddStep(Format('Etapa %d', [LNum]), 'Nova etapa dinâmica', siRocket, True);
  UpdateWizardStatusPanel;
  LogEvent(Format('AddStep: "Etapa %d" adicionada ao Assistente.', [LNum]));
end;

procedure TFormDemo.btnResetClick(Sender: TObject);
begin
  if Assigned(FHeroStepper) then
  begin
    FHeroStepper.Reset;
    UpdateWizardStatusPanel;
    LogEvent('Reset: Assistente reiniciado para a Etapa 1.');
  end;
end;

procedure TFormDemo.HandleStepChanging(Sender: TObject; OldIndex, NewIndex: Integer;
  var AllowChange: Boolean);
begin
  if (Sender = FHeroStepper) and (OldIndex >= 0) and (OldIndex < FHeroStepper.Steps.Count) then
    if FHeroStepper.Steps[OldIndex].State = ssError then
      FHeroStepper.SetStepError(OldIndex, False);
end;

procedure TFormDemo.HandleStepChange(Sender: TObject; StepIndex: Integer);
begin
  UpdateWizardStatusPanel;
  if (Sender = FHeroStepper) and (StepIndex >= 0) and (StepIndex < FHeroStepper.Steps.Count) then
    LogEvent(Format('OnStepChange: Etapa %d — "%s" (%d%%).', [
      StepIndex + 1,
      FHeroStepper.Steps[StepIndex].Title,
      FHeroStepper.ProgressPercent
    ]));
end;

procedure TFormDemo.HandleStepClick(Sender: TObject; StepIndex: Integer);
begin
  if (Sender = FHeroStepper) and (StepIndex >= 0) and (StepIndex < FHeroStepper.Steps.Count) then
    LogEvent(Format('OnStepClick: clique na Etapa %d ("%s").', [
      StepIndex + 1, FHeroStepper.Steps[StepIndex].Title
    ]));
end;

procedure TFormDemo.HandleFinish(Sender: TObject);
begin
  UpdateWizardStatusPanel;
  LogEvent('OnFinish: todas as etapas do Assistente foram concluídas (100%)!');
end;

procedure TFormDemo.HandleShowcaseStepChange(Sender: TObject; StepIndex: Integer);
var
  LSt: TFluiStepper;
begin
  if Sender is TFluiStepper then
  begin
    LSt := TFluiStepper(Sender);
    if (StepIndex >= 0) and (StepIndex < LSt.Steps.Count) then
      LogEvent(Format('Showcase: etapa "%s" selecionada.', [LSt.Steps[StepIndex].Title]));
  end;
end;

end.
