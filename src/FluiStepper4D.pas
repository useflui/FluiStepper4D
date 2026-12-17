unit FluiStepper4D;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Classes,
  System.Types,
  System.UITypes,
  System.Math,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.ExtCtrls,
  Winapi.GDIPAPI,
  Winapi.GDIPOBJ;

const
  FLUI_ZINC_900   = $001B1818; // #18181B
  FLUI_ZINC_700   = $00463F3F; // #3F3F46
  FLUI_ZINC_500   = $007A7171; // #71717A
  FLUI_ZINC_400   = $00AAA1A1; // #A1A1AA
  FLUI_ZINC_300   = $00D8D4D4; // #D4D4D8
  FLUI_ZINC_200   = $00E7E4E4; // #E4E4E7
  FLUI_ZINC_100   = $00F5F4F4; // #F4F4F5
  FLUI_ZINC_50    = $00FAFAFA; // #FAFAFA
  FLUI_BLUE_600   = $00EB6325; // #2563EB
  FLUI_BLUE_50    = $00FFF6EF; // #EFF6FF
  FLUI_EMERALD    = $00699605; // #059669
  FLUI_EMERALD_50 = $00F5FDEC; // #ECFDF5
  FLUI_RED_600    = $002626DC; // #DC2626
  FLUI_RED_50     = $00F2F2FE; // #FEF2F2
  FLUI_AMBER_600  = $000677D9; // #D97706
  FLUI_AMBER_50   = $00EBFBFF; // #FFFBEB

type
  TFluiStepper = class;

  TFluiStepState = (
    ssAuto,
    ssPending,
    ssActive,
    ssCompleted,
    ssError,
    ssLoading
  );

  TFluiStepIcon = (
    siNumber,
    siUser,
    siMail,
    siLock,
    siCreditCard,
    siCheck,
    siSettings,
    siFile,
    siTruck,
    siRocket,
    siStar
  );

  TFluiStepperOrientation = (
    soHorizontal,
    soVertical
  );

  TFluiStepperStyle = (
    stDefault,
    stCirclesOnly,
    stProgressBar,
    stCards,
    stDots
  );

  TFluiStepChangingEvent = procedure(Sender: TObject; OldIndex, NewIndex: Integer;
    var AllowChange: Boolean) of object;
  TFluiStepEvent = procedure(Sender: TObject; StepIndex: Integer) of object;

  TFluiStepperItem = class(TCollectionItem)
  private
    FTitle: string;
    FDescription: string;
    FState: TFluiStepState;
    FIcon: TFluiStepIcon;
    FOptional: Boolean;
    FEnabled: Boolean;
    FBadgeText: string;
    procedure SetTitle(const Value: string);
    procedure SetDescription(const Value: string);
    procedure SetState(const Value: TFluiStepState);
    procedure SetIcon(const Value: TFluiStepIcon);
    procedure SetOptional(const Value: Boolean);
    procedure SetEnabled(const Value: Boolean);
    procedure SetBadgeText(const Value: string);
  protected
    function GetDisplayName: string; override;
  public
    constructor Create(Collection: TCollection); override;
    procedure Assign(Source: TPersistent); override;
  published
    property Title: string read FTitle write SetTitle;
    property Description: string read FDescription write SetDescription;
    property State: TFluiStepState read FState write SetState default ssAuto;
    property Icon: TFluiStepIcon read FIcon write SetIcon default siNumber;
    property Optional: Boolean read FOptional write SetOptional default False;
    property Enabled: Boolean read FEnabled write SetEnabled default True;
    property BadgeText: string read FBadgeText write SetBadgeText;
  end;

  TFluiStepperItems = class(TOwnedCollection)
  private
    function GetItem(Index: Integer): TFluiStepperItem;
    procedure SetItem(Index: Integer; const Value: TFluiStepperItem);
  protected
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(AOwner: TPersistent);
    function Add: TFluiStepperItem;
    property Items[Index: Integer]: TFluiStepperItem read GetItem write SetItem; default;
  end;

  TFluiStepper = class(TCustomControl)
  private
    FSteps: TFluiStepperItems;
    FActiveStepIndex: Integer;
    FMaxReachedIndex: Integer;
    FOrientation: TFluiStepperOrientation;
    FStyle: TFluiStepperStyle;
    FIndicatorSize: Integer;
    FConnectorThickness: Single;
    FStepSpacing: Integer;
    FRounding: Integer;
    FAllowClickNavigation: Boolean;
    FAllowJumpAhead: Boolean;
    FAnimateTransitions: Boolean;

    FActiveColor: TColor;
    FCompletedColor: TColor;
    FPendingColor: TColor;
    FErrorColor: TColor;
    FConnectorColor: TColor;
    FTitleColor: TColor;
    FDescriptionColor: TColor;

    FAnimTimer: TTimer;
    FAnimProgress: Single;
    FStartProgress: Single;
    FTargetProgress: Single;
    FAnimStartTick: Cardinal;
    FSpinnerAngle: Single;

    FHoveredIndex: Integer;
    FKeyboardFocused: Boolean;
    FStepHitRects: TArray<TRect>;

    FOnStepChanging: TFluiStepChangingEvent;
    FOnStepChange: TFluiStepEvent;
    FOnStepClick: TFluiStepEvent;
    FOnFinish: TNotifyEvent;

    procedure SetSteps(const Value: TFluiStepperItems);
    procedure SetActiveStepIndex(const Value: Integer);
    procedure SetOrientation(const Value: TFluiStepperOrientation);
    procedure SetStyle(const Value: TFluiStepperStyle);
    procedure SetIndicatorSize(const Value: Integer);
    procedure SetConnectorThickness(const Value: Single);
    procedure SetStepSpacing(const Value: Integer);
    procedure SetRounding(const Value: Integer);
    procedure SetAllowClickNavigation(const Value: Boolean);
    procedure SetAllowJumpAhead(const Value: Boolean);
    procedure SetAnimateTransitions(const Value: Boolean);
    procedure SetActiveColor(const Value: TColor);
    procedure SetCompletedColor(const Value: TColor);
    procedure SetPendingColor(const Value: TColor);
    procedure SetErrorColor(const Value: TColor);
    procedure SetConnectorColor(const Value: TColor);
    procedure SetTitleColor(const Value: TColor);
    procedure SetDescriptionColor(const Value: TColor);

    function IsConnectorThicknessStored: Boolean;
    function HasAnyLoadingStep: Boolean;
    procedure EnsureAnimTimer;
    procedure UpdateTimerState;
    procedure StartProgressAnimation(ATarget: Single);
    procedure AnimTimerTick(Sender: TObject);

    function ResolveStepState(AIndex: Integer): TFluiStepState;
    function CanNavigateToStep(AIndex: Integer): Boolean;
    function InternalGoToStep(AIndex: Integer; AFromUser: Boolean): Boolean;

    // GDI+ helpers
    function ColorToGDIP(AColor: TColor; AAlpha: Byte = 255): TGPColor;
    function AdjustBrightness(AColor: TColor; ADelta: Integer): TColor;
    function BlendWithWhite(AColor: TColor; AWeight: Single): TColor;
    function CreateRoundRectPath(const ARect: TGPRectF; ARadius: Single): TGPGraphicsPath;
    function CreateFontFamilySafe(const AFontName: string): TGPFontFamily;
    function GetGDIPlusFontStyle(AStyle: TFontStyles): Integer;
    procedure DrawTextGDIP(AGraphics: TGPGraphics; const AText: string;
      const ARect: TGPRectF; const AFontName: string; AFontSize: Single;
      AFontStyle: TFontStyles; AColor: TColor; AAlpha: Byte = 255;
      AAlign: TStringAlignment = StringAlignmentNear;
      ALineAlign: TStringAlignment = StringAlignmentCenter;
      ANoWrap: Boolean = True);
    function MeasureTextWidthGDIP(AGraphics: TGPGraphics; const AText: string;
      const AFontName: string; AFontSize: Single; AFontStyle: TFontStyles): Single;

    // Vector glyph & badge drawing
    procedure DrawStepGlyph(AGraphics: TGPGraphics; CX, CY, ASize: Single;
      AIcon: TFluiStepIcon; AStepIndex: Integer; AState: TFluiStepState;
      AGlyphColor: TColor);
    procedure DrawStepIndicator(AGraphics: TGPGraphics; CX, CY, ADiam: Single;
      AIndex: Integer; AState: TFluiStepState; AIsHovered, AIsFocused: Boolean);
    procedure DrawBadgePill(AGraphics: TGPGraphics; AX, AY: Single;
      const AText: string; ATextColor, ABgColor: TColor; out AWidth: Single);
    procedure GetStateColors(AState: TFluiStepState; out AAccent, ABgTint: TColor);

    // Style renderers
    procedure PaintDefaultHorizontal(AGraphics: TGPGraphics);
    procedure PaintDefaultVertical(AGraphics: TGPGraphics);
    procedure PaintCirclesOnlyHorizontal(AGraphics: TGPGraphics);
    procedure PaintCirclesOnlyVertical(AGraphics: TGPGraphics);
    procedure PaintProgressBarHorizontal(AGraphics: TGPGraphics);
    procedure PaintProgressBarVertical(AGraphics: TGPGraphics);
    procedure PaintCardsHorizontal(AGraphics: TGPGraphics);
    procedure PaintCardsVertical(AGraphics: TGPGraphics);
    procedure PaintDots(AGraphics: TGPGraphics);

    function HitTestStep(X, Y: Integer): Integer;
  protected
    procedure CollectionChanged;
    procedure Loaded; override;
    procedure Paint; override;
    procedure Resize; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure CMEnabledChanged(var Message: TMessage); message CM_ENABLEDCHANGED;
    procedure CMFontChanged(var Message: TMessage); message CM_FONTCHANGED;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMGetDlgCode(var Message: TWMGetDlgCode); message WM_GETDLGCODE;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    function AddStep(const ATitle: string; const ADescription: string = '';
      AIcon: TFluiStepIcon = siNumber; AOptional: Boolean = False;
      const ABadgeText: string = ''; AState: TFluiStepState = ssAuto): TFluiStepperItem;
    function NextStep: Boolean;
    function PrevStep: Boolean;
    function GoToStep(AIndex: Integer): Boolean;
    procedure CompleteCurrentStep;
    procedure SetStepError(AIndex: Integer; AIsError: Boolean = True);
    procedure SetStepLoading(AIndex: Integer; AIsLoading: Boolean = True);
    procedure Reset;
    function IsFirstStep: Boolean;
    function IsLastStep: Boolean;
    function ProgressPercent: Integer;
  published
    property Align;
    property Anchors;
    property Color default clWhite;
    property Constraints;
    property Cursor;
    property Enabled;
    property Font;
    property ParentColor default False;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property TabOrder;
    property TabStop default True;
    property Visible;

    property Steps: TFluiStepperItems read FSteps write SetSteps;
    property ActiveStepIndex: Integer read FActiveStepIndex write SetActiveStepIndex default 0;
    property Orientation: TFluiStepperOrientation read FOrientation write SetOrientation default soHorizontal;
    property Style: TFluiStepperStyle read FStyle write SetStyle default stDefault;
    property IndicatorSize: Integer read FIndicatorSize write SetIndicatorSize default 34;
    property ConnectorThickness: Single read FConnectorThickness write SetConnectorThickness stored IsConnectorThicknessStored;
    property StepSpacing: Integer read FStepSpacing write SetStepSpacing default 16;
    property Rounding: Integer read FRounding write SetRounding default 10;
    property AllowClickNavigation: Boolean read FAllowClickNavigation write SetAllowClickNavigation default True;
    property AllowJumpAhead: Boolean read FAllowJumpAhead write SetAllowJumpAhead default False;
    property AnimateTransitions: Boolean read FAnimateTransitions write SetAnimateTransitions default True;

    property ActiveColor: TColor read FActiveColor write SetActiveColor default FLUI_BLUE_600;
    property CompletedColor: TColor read FCompletedColor write SetCompletedColor default FLUI_EMERALD;
    property PendingColor: TColor read FPendingColor write SetPendingColor default FLUI_ZINC_200;
    property ErrorColor: TColor read FErrorColor write SetErrorColor default FLUI_RED_600;
    property ConnectorColor: TColor read FConnectorColor write SetConnectorColor default FLUI_ZINC_200;
    property TitleColor: TColor read FTitleColor write SetTitleColor default FLUI_ZINC_900;
    property DescriptionColor: TColor read FDescriptionColor write SetDescriptionColor default FLUI_ZINC_500;

    property OnStepChanging: TFluiStepChangingEvent read FOnStepChanging write FOnStepChanging;
    property OnStepChange: TFluiStepEvent read FOnStepChange write FOnStepChange;
    property OnStepClick: TFluiStepEvent read FOnStepClick write FOnStepClick;
    property OnFinish: TNotifyEvent read FOnFinish write FOnFinish;
  end;

procedure Register;

implementation

const
  ANIM_DURATION_MS = 220;

procedure Register;
begin
  RegisterComponents('FLUI', [TFluiStepper]);
end;

function EaseOutCubic(T: Single): Single;
var
  LInv: Single;
begin
  LInv := 1.0 - EnsureRange(T, 0.0, 1.0);
  Result := 1.0 - (LInv * LInv * LInv);
end;

{ TFluiStepperItem }

constructor TFluiStepperItem.Create(Collection: TCollection);
begin
  inherited Create(Collection);
  FTitle := Format('Etapa %d', [Index + 1]);
  FDescription := '';
  FState := ssAuto;
  FIcon := siNumber;
  FOptional := False;
  FEnabled := True;
  FBadgeText := '';
end;

procedure TFluiStepperItem.Assign(Source: TPersistent);
var
  LSrc: TFluiStepperItem;
begin
  if Source is TFluiStepperItem then
  begin
    LSrc := TFluiStepperItem(Source);
    FTitle := LSrc.FTitle;
    FDescription := LSrc.FDescription;
    FState := LSrc.FState;
    FIcon := LSrc.FIcon;
    FOptional := LSrc.FOptional;
    FEnabled := LSrc.FEnabled;
    FBadgeText := LSrc.FBadgeText;
    Changed(False);
  end
  else
    inherited Assign(Source);
end;

function TFluiStepperItem.GetDisplayName: string;
begin
  if FTitle <> '' then
    Result := FTitle
  else
    Result := inherited GetDisplayName;
end;

procedure TFluiStepperItem.SetTitle(const Value: string);
begin
  if FTitle <> Value then
  begin
    FTitle := Value;
    Changed(False);
  end;
end;

procedure TFluiStepperItem.SetDescription(const Value: string);
begin
  if FDescription <> Value then
  begin
    FDescription := Value;
    Changed(False);
  end;
end;

procedure TFluiStepperItem.SetState(const Value: TFluiStepState);
begin
  if FState <> Value then
  begin
    FState := Value;
    Changed(False);
  end;
end;

procedure TFluiStepperItem.SetIcon(const Value: TFluiStepIcon);
begin
  if FIcon <> Value then
  begin
    FIcon := Value;
    Changed(False);
  end;
end;

procedure TFluiStepperItem.SetOptional(const Value: Boolean);
begin
  if FOptional <> Value then
  begin
    FOptional := Value;
    Changed(False);
  end;
end;

procedure TFluiStepperItem.SetEnabled(const Value: Boolean);
begin
  if FEnabled <> Value then
  begin
    FEnabled := Value;
    Changed(False);
  end;
end;

procedure TFluiStepperItem.SetBadgeText(const Value: string);
begin
  if FBadgeText <> Value then
  begin
    FBadgeText := Value;
    Changed(False);
  end;
end;

{ TFluiStepperItems }

constructor TFluiStepperItems.Create(AOwner: TPersistent);
begin
  inherited Create(AOwner, TFluiStepperItem);
end;

function TFluiStepperItems.Add: TFluiStepperItem;
begin
  Result := TFluiStepperItem(inherited Add);
end;

function TFluiStepperItems.GetItem(Index: Integer): TFluiStepperItem;
begin
  Result := TFluiStepperItem(inherited GetItem(Index));
end;

procedure TFluiStepperItems.SetItem(Index: Integer; const Value: TFluiStepperItem);
begin
  inherited SetItem(Index, Value);
end;

procedure TFluiStepperItems.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
  if GetOwner is TFluiStepper then
    TFluiStepper(GetOwner).CollectionChanged;
end;

{ TFluiStepper }

constructor TFluiStepper.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque, csClickEvents];
  DoubleBuffered := True;
  TabStop := True;
  ParentColor := False;
  Color := clWhite;
  Width := 620;
  Height := 96;

  Font.Name := 'Google Sans';
  Font.Size := 9;
  Font.Color := FLUI_ZINC_900;

  FSteps := TFluiStepperItems.Create(Self);
  FActiveStepIndex := 0;
  FMaxReachedIndex := 0;
  FOrientation := soHorizontal;
  FStyle := stDefault;
  FIndicatorSize := 34;
  FConnectorThickness := 2.5;
  FStepSpacing := 16;
  FRounding := 10;
  FAllowClickNavigation := True;
  FAllowJumpAhead := False;
  FAnimateTransitions := True;

  FActiveColor := FLUI_BLUE_600;
  FCompletedColor := FLUI_EMERALD;
  FPendingColor := FLUI_ZINC_200;
  FErrorColor := FLUI_RED_600;
  FConnectorColor := FLUI_ZINC_200;
  FTitleColor := FLUI_ZINC_900;
  FDescriptionColor := FLUI_ZINC_500;

  FAnimProgress := 0.0;
  FStartProgress := 0.0;
  FTargetProgress := 0.0;
  FSpinnerAngle := 0.0;
  FHoveredIndex := -1;
  FKeyboardFocused := False;
end;

destructor TFluiStepper.Destroy;
begin
  if Assigned(FAnimTimer) then
  begin
    FAnimTimer.Enabled := False;
    FreeAndNil(FAnimTimer);
  end;
  FreeAndNil(FSteps);
  inherited Destroy;
end;

procedure TFluiStepper.Loaded;
begin
  inherited Loaded;
  FAnimProgress := FActiveStepIndex * 1.0;
  FTargetProgress := FAnimProgress;
  FMaxReachedIndex := Max(FMaxReachedIndex, FActiveStepIndex);
  UpdateTimerState;
  Invalidate;
end;

procedure TFluiStepper.CollectionChanged;
begin
  if FSteps.Count = 0 then
  begin
    FActiveStepIndex := 0;
    FMaxReachedIndex := 0;
    FAnimProgress := 0.0;
    FTargetProgress := 0.0;
  end
  else
  begin
    if FActiveStepIndex >= FSteps.Count then
      FActiveStepIndex := FSteps.Count - 1;
    if FActiveStepIndex < 0 then
      FActiveStepIndex := 0;
    if FMaxReachedIndex >= FSteps.Count then
      FMaxReachedIndex := FSteps.Count - 1;
  end;
  UpdateTimerState;
  Invalidate;
end;

function TFluiStepper.IsConnectorThicknessStored: Boolean;
begin
  Result := Abs(FConnectorThickness - 2.5) > 0.001;
end;

function TFluiStepper.HasAnyLoadingStep: Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to FSteps.Count - 1 do
    if ResolveStepState(I) = ssLoading then
      Exit(True);
end;

procedure TFluiStepper.EnsureAnimTimer;
begin
  if (FAnimTimer = nil) and (not (csDesigning in ComponentState)) then
  begin
    FAnimTimer := TTimer.Create(Self);
    FAnimTimer.Enabled := False;
    FAnimTimer.Interval := 16;
    FAnimTimer.OnTimer := AnimTimerTick;
  end;
end;

procedure TFluiStepper.UpdateTimerState;
var
  LNeedsAnim: Boolean;
begin
  if csDesigning in ComponentState then
    Exit;

  LNeedsAnim := HasAnyLoadingStep or
    (FAnimateTransitions and (Abs(FAnimProgress - FTargetProgress) > 0.002));

  if LNeedsAnim then
  begin
    EnsureAnimTimer;
    if Assigned(FAnimTimer) and (not FAnimTimer.Enabled) then
      FAnimTimer.Enabled := True;
  end
  else if Assigned(FAnimTimer) and FAnimTimer.Enabled then
    FAnimTimer.Enabled := False;
end;

procedure TFluiStepper.StartProgressAnimation(ATarget: Single);
begin
  FTargetProgress := ATarget;
  if (not FAnimateTransitions) or (csDesigning in ComponentState) or
     (not HandleAllocated) then
  begin
    FAnimProgress := ATarget;
    UpdateTimerState;
    Invalidate;
    Exit;
  end;

  FStartProgress := FAnimProgress;
  FAnimStartTick := GetTickCount;
  UpdateTimerState;
end;

procedure TFluiStepper.AnimTimerTick(Sender: TObject);
var
  LElapsed: Cardinal;
  LT: Single;
  LNeedsRepaint: Boolean;
begin
  LNeedsRepaint := False;

  if Abs(FAnimProgress - FTargetProgress) > 0.002 then
  begin
    LElapsed := GetTickCount - FAnimStartTick;
    LT := Min(1.0, LElapsed / ANIM_DURATION_MS);
    FAnimProgress := FStartProgress + (FTargetProgress - FStartProgress) * EaseOutCubic(LT);
    if LT >= 1.0 then
      FAnimProgress := FTargetProgress;
    LNeedsRepaint := True;
  end;

  if HasAnyLoadingStep then
  begin
    FSpinnerAngle := FSpinnerAngle + 7.5;
    if FSpinnerAngle >= 360.0 then
      FSpinnerAngle := FSpinnerAngle - 360.0;
    LNeedsRepaint := True;
  end;

  if LNeedsRepaint then
    Invalidate;

  UpdateTimerState;
end;

function TFluiStepper.ResolveStepState(AIndex: Integer): TFluiStepState;
var
  LStep: TFluiStepperItem;
begin
  if (AIndex < 0) or (AIndex >= FSteps.Count) then
    Exit(ssPending);
  LStep := FSteps[AIndex];
  if LStep.State <> ssAuto then
    Result := LStep.State
  else if AIndex < FActiveStepIndex then
    Result := ssCompleted
  else if AIndex = FActiveStepIndex then
    Result := ssActive
  else
    Result := ssPending;
end;

function TFluiStepper.CanNavigateToStep(AIndex: Integer): Boolean;
begin
  Result := False;
  if (not Enabled) or (AIndex < 0) or (AIndex >= FSteps.Count) then
    Exit;
  if not FSteps[AIndex].Enabled then
    Exit;
  if FAllowJumpAhead then
    Exit(True);
  Result := (AIndex <= Max(FMaxReachedIndex, FActiveStepIndex));
end;

function TFluiStepper.InternalGoToStep(AIndex: Integer; AFromUser: Boolean): Boolean;
var
  LAllow: Boolean;
  LOldIndex: Integer;
begin
  Result := False;
  if (AIndex < 0) or (AIndex >= FSteps.Count) then
    Exit;
  if AFromUser and (not CanNavigateToStep(AIndex)) then
    Exit;
  if AIndex = FActiveStepIndex then
    Exit(True);

  LOldIndex := FActiveStepIndex;
  LAllow := True;
  if Assigned(FOnStepChanging) then
    FOnStepChanging(Self, LOldIndex, AIndex, LAllow);
  if not LAllow then
    Exit(False);

  FActiveStepIndex := AIndex;
  if FActiveStepIndex > FMaxReachedIndex then
    FMaxReachedIndex := FActiveStepIndex;

  StartProgressAnimation(FActiveStepIndex * 1.0);
  if Assigned(FOnStepChange) then
    FOnStepChange(Self, FActiveStepIndex);
  Result := True;
end;

{ GDI+ Helpers }

function TFluiStepper.ColorToGDIP(AColor: TColor; AAlpha: Byte): TGPColor;
var
  LRGB: LongInt;
begin
  LRGB := ColorToRGB(AColor);
  Result := MakeColor(AAlpha, GetRValue(LRGB), GetGValue(LRGB), GetBValue(LRGB));
end;

function TFluiStepper.AdjustBrightness(AColor: TColor; ADelta: Integer): TColor;
var
  LRGB: LongInt;
  R, G, B: Integer;
begin
  LRGB := ColorToRGB(AColor);
  R := EnsureRange(GetRValue(LRGB) + ADelta, 0, 255);
  G := EnsureRange(GetGValue(LRGB) + ADelta, 0, 255);
  B := EnsureRange(GetBValue(LRGB) + ADelta, 0, 255);
  Result := RGB(R, G, B);
end;

function TFluiStepper.BlendWithWhite(AColor: TColor; AWeight: Single): TColor;
var
  LRGB: LongInt;
  R, G, B: Integer;
  LW: Single;
begin
  LW := EnsureRange(AWeight, 0.0, 1.0);
  LRGB := ColorToRGB(AColor);
  R := Round(GetRValue(LRGB) * LW + 255.0 * (1.0 - LW));
  G := Round(GetGValue(LRGB) * LW + 255.0 * (1.0 - LW));
  B := Round(GetBValue(LRGB) * LW + 255.0 * (1.0 - LW));
  Result := RGB(EnsureRange(R, 0, 255), EnsureRange(G, 0, 255), EnsureRange(B, 0, 255));
end;

function TFluiStepper.CreateRoundRectPath(const ARect: TGPRectF; ARadius: Single): TGPGraphicsPath;
var
  LPath: TGPGraphicsPath;
  LDiam, LMaxR: Single;
begin
  LPath := TGPGraphicsPath.Create;
  LMaxR := Min(ARect.Width, ARect.Height) * 0.5;
  if ARadius > LMaxR then
    ARadius := LMaxR;
  if ARadius <= 0.5 then
  begin
    LPath.AddRectangle(ARect);
    Result := LPath;
    Exit;
  end;

  LDiam := ARadius * 2.0;
  LPath.AddArc(ARect.X, ARect.Y, LDiam, LDiam, 180, 90);
  LPath.AddArc(ARect.X + ARect.Width - LDiam, ARect.Y, LDiam, LDiam, 270, 90);
  LPath.AddArc(ARect.X + ARect.Width - LDiam, ARect.Y + ARect.Height - LDiam, LDiam, LDiam, 0, 90);
  LPath.AddArc(ARect.X, ARect.Y + ARect.Height - LDiam, LDiam, LDiam, 90, 90);
  LPath.CloseFigure;
  Result := LPath;
end;

function TFluiStepper.CreateFontFamilySafe(const AFontName: string): TGPFontFamily;
begin
  Result := TGPFontFamily.Create(AFontName);
  if Result.GetLastStatus <> Ok then
  begin
    Result.Free;
    Result := TGPFontFamily.Create('Segoe UI');
    if Result.GetLastStatus <> Ok then
    begin
      Result.Free;
      Result := TGPFontFamily.GenericSansSerif.Clone;
    end;
  end;
end;

function TFluiStepper.GetGDIPlusFontStyle(AStyle: TFontStyles): Integer;
begin
  Result := FontStyleRegular;
  if fsBold in AStyle then
    Result := Result or FontStyleBold;
  if fsItalic in AStyle then
    Result := Result or FontStyleItalic;
  if fsUnderline in AStyle then
    Result := Result or FontStyleUnderline;
  if fsStrikeOut in AStyle then
    Result := Result or FontStyleStrikeout;
end;

procedure TFluiStepper.DrawTextGDIP(AGraphics: TGPGraphics; const AText: string;
  const ARect: TGPRectF; const AFontName: string; AFontSize: Single;
  AFontStyle: TFontStyles; AColor: TColor; AAlpha: Byte;
  AAlign, ALineAlign: TStringAlignment; ANoWrap: Boolean);
var
  LFamily: TGPFontFamily;
  LFont: TGPFont;
  LBrush: TGPSolidBrush;
  LFormat: TGPStringFormat;
begin
  if (AText = '') or (ARect.Width <= 1) or (ARect.Height <= 1) then
    Exit;

  LFamily := CreateFontFamilySafe(AFontName);
  try
    LFont := TGPFont.Create(LFamily, AFontSize, GetGDIPlusFontStyle(AFontStyle), UnitPoint);
    try
      LBrush := TGPSolidBrush.Create(ColorToGDIP(AColor, AAlpha));
      try
        LFormat := TGPStringFormat.Create;
        try
          if ANoWrap then
            LFormat.SetFormatFlags(StringFormatFlagsNoWrap);
          LFormat.SetAlignment(AAlign);
          LFormat.SetLineAlignment(ALineAlign);
          LFormat.SetTrimming(StringTrimmingEllipsisCharacter);
          AGraphics.DrawString(AText, Length(AText), LFont, ARect, LFormat, LBrush);
        finally
          LFormat.Free;
        end;
      finally
        LBrush.Free;
      end;
    finally
      LFont.Free;
    end;
  finally
    LFamily.Free;
  end;
end;

function TFluiStepper.MeasureTextWidthGDIP(AGraphics: TGPGraphics; const AText: string;
  const AFontName: string; AFontSize: Single; AFontStyle: TFontStyles): Single;
var
  LFamily: TGPFontFamily;
  LFont: TGPFont;
  LFormat: TGPStringFormat;
  LBound, LLayout: TGPRectF;
begin
  Result := 0;
  if AText = '' then
    Exit;

  LFamily := CreateFontFamilySafe(AFontName);
  try
    LFont := TGPFont.Create(LFamily, AFontSize, GetGDIPlusFontStyle(AFontStyle), UnitPoint);
    try
      LFormat := TGPStringFormat.Create;
      try
        LFormat.SetFormatFlags(StringFormatFlagsNoWrap or StringFormatFlagsMeasureTrailingSpaces);
        LLayout := MakeRect(0.0, 0.0, 2000.0, 100.0);
        AGraphics.MeasureString(AText, Length(AText), LFont, LLayout, LFormat, LBound);
        Result := LBound.Width;
      finally
        LFormat.Free;
      end;
    finally
      LFont.Free;
    end;
  finally
    LFamily.Free;
  end;
end;

procedure TFluiStepper.GetStateColors(AState: TFluiStepState; out AAccent, ABgTint: TColor);
begin
  case AState of
    ssCompleted:
      begin
        AAccent := FCompletedColor;
        ABgTint := BlendWithWhite(FCompletedColor, 0.12);
      end;
    ssActive:
      begin
        AAccent := FActiveColor;
        ABgTint := BlendWithWhite(FActiveColor, 0.10);
      end;
    ssError:
      begin
        AAccent := FErrorColor;
        ABgTint := BlendWithWhite(FErrorColor, 0.11);
      end;
    ssLoading:
      begin
        AAccent := FActiveColor;
        ABgTint := BlendWithWhite(FActiveColor, 0.10);
      end;
  else
    AAccent := FLUI_ZINC_500;
    ABgTint := FLUI_ZINC_100;
  end;
end;

procedure TFluiStepper.DrawBadgePill(AGraphics: TGPGraphics; AX, AY: Single;
  const AText: string; ATextColor, ABgColor: TColor; out AWidth: Single);
var
  LRect: TGPRectF;
  LPath: TGPGraphicsPath;
  LBrush: TGPSolidBrush;
  LPen: TGPPen;
begin
  AWidth := 0;
  if AText = '' then
    Exit;

  AWidth := MeasureTextWidthGDIP(AGraphics, AText, Font.Name, 7.2, [fsBold]) + 14.0;
  LRect := MakeRect(AX, AY, AWidth, 18.0);
  LPath := CreateRoundRectPath(LRect, 9.0);
  try
    LBrush := TGPSolidBrush.Create(ColorToGDIP(ABgColor));
    try
      AGraphics.FillPath(LBrush, LPath);
    finally
      LBrush.Free;
    end;
    LPen := TGPPen.Create(ColorToGDIP(ATextColor, 85), 1.0);
    try
      AGraphics.DrawPath(LPen, LPath);
    finally
      LPen.Free;
    end;
  finally
    LPath.Free;
  end;

  DrawTextGDIP(AGraphics, AText, LRect, Font.Name, 7.2, [fsBold], ATextColor,
    255, StringAlignmentCenter, StringAlignmentCenter, True);
end;

procedure TFluiStepper.DrawStepGlyph(AGraphics: TGPGraphics; CX, CY, ASize: Single;
  AIcon: TFluiStepIcon; AStepIndex: Integer; AState: TFluiStepState;
  AGlyphColor: TColor);
var
  LPen: TGPPen;
  LBrush: TGPSolidBrush;
  LPath: TGPGraphicsPath;
  LR, LStroke: Single;
  LRect: TGPRectF;
  LPts: array[0..9] of TGPPointF;
  I: Integer;
  LAng, LRad: Single;
begin
  LR := ASize * 0.28;
  LStroke := Max(1.5, ASize * 0.055);

  // Loading spinner overrides icon
  if AState = ssLoading then
  begin
    LRect := MakeRect(CX - LR * 1.1, CY - LR * 1.1, LR * 2.2, LR * 2.2);
    LPen := TGPPen.Create(ColorToGDIP(AGlyphColor, 55), LStroke);
    try
      AGraphics.DrawEllipse(LPen, LRect);
    finally
      LPen.Free;
    end;
    LPen := TGPPen.Create(ColorToGDIP(AGlyphColor, 255), LStroke);
    try
      LPen.SetStartCap(LineCapRound);
      LPen.SetEndCap(LineCapRound);
      AGraphics.DrawArc(LPen, LRect, FSpinnerAngle, 250.0);
    finally
      LPen.Free;
    end;
    Exit;
  end;

  // Error cross overrides icon
  if AState = ssError then
  begin
    LPen := TGPPen.Create(ColorToGDIP(AGlyphColor), LStroke * 1.15);
    try
      LPen.SetStartCap(LineCapRound);
      LPen.SetEndCap(LineCapRound);
      AGraphics.DrawLine(LPen, CX - LR * 0.65, CY - LR * 0.65, CX + LR * 0.65, CY + LR * 0.65);
      AGraphics.DrawLine(LPen, CX + LR * 0.65, CY - LR * 0.65, CX - LR * 0.65, CY + LR * 0.65);
    finally
      LPen.Free;
    end;
    Exit;
  end;

  // Completed always shows crisp checkmark
  if AState = ssCompleted then
    AIcon := siCheck;

  if AIcon = siNumber then
  begin
    LRect := MakeRect(CX - ASize * 0.45, CY - ASize * 0.45, ASize * 0.9, ASize * 0.9);
    DrawTextGDIP(AGraphics, IntToStr(AStepIndex + 1), LRect, Font.Name,
      Max(7.5, ASize * 0.28), [fsBold], AGlyphColor, 255,
      StringAlignmentCenter, StringAlignmentCenter, True);
    Exit;
  end;

  LPen := TGPPen.Create(ColorToGDIP(AGlyphColor), LStroke);
  try
    LPen.SetStartCap(LineCapRound);
    LPen.SetEndCap(LineCapRound);
    LPen.SetLineJoin(LineJoinRound);

    case AIcon of
      siCheck:
        begin
          LPts[0] := MakePoint(CX - LR * 0.78, CY + LR * 0.05);
          LPts[1] := MakePoint(CX - LR * 0.20, CY + LR * 0.62);
          LPts[2] := MakePoint(CX + LR * 0.82, CY - LR * 0.56);
          AGraphics.DrawLines(LPen, PGPPointF(@LPts[0]), 3);
        end;

      siUser:
        begin
          AGraphics.DrawEllipse(LPen, CX - LR * 0.42, CY - LR * 0.92, LR * 0.84, LR * 0.84);
          AGraphics.DrawArc(LPen, CX - LR * 0.85, CY + LR * 0.14, LR * 1.70, LR * 1.25, 195, 150);
        end;

      siMail:
        begin
          LRect := MakeRect(CX - LR * 0.95, CY - LR * 0.68, LR * 1.90, LR * 1.36);
          LPath := CreateRoundRectPath(LRect, 2.0);
          try
            AGraphics.DrawPath(LPen, LPath);
          finally
            LPath.Free;
          end;
          LPts[0] := MakePoint(LRect.X + 1.0, LRect.Y + 1.2);
          LPts[1] := MakePoint(CX, CY + LR * 0.14);
          LPts[2] := MakePoint(LRect.X + LRect.Width - 1.0, LRect.Y + 1.2);
          AGraphics.DrawLines(LPen, PGPPointF(@LPts[0]), 3);
        end;

      siLock:
        begin
          AGraphics.DrawArc(LPen, CX - LR * 0.48, CY - LR * 0.95, LR * 0.96, LR * 0.95, 180, 180);
          LRect := MakeRect(CX - LR * 0.75, CY - LR * 0.15, LR * 1.50, LR * 1.05);
          LPath := CreateRoundRectPath(LRect, 2.0);
          try
            AGraphics.DrawPath(LPen, LPath);
          finally
            LPath.Free;
          end;
          LBrush := TGPSolidBrush.Create(ColorToGDIP(AGlyphColor));
          try
            AGraphics.FillEllipse(LBrush, CX - LR * 0.15, CY + LR * 0.22, LR * 0.30, LR * 0.30);
          finally
            LBrush.Free;
          end;
        end;

      siCreditCard:
        begin
          LRect := MakeRect(CX - LR * 0.98, CY - LR * 0.68, LR * 1.96, LR * 1.36);
          LPath := CreateRoundRectPath(LRect, 2.2);
          try
            AGraphics.DrawPath(LPen, LPath);
          finally
            LPath.Free;
          end;
          AGraphics.DrawLine(LPen, LRect.X + 0.8, CY - LR * 0.16,
            LRect.X + LRect.Width - 0.8, CY - LR * 0.16);
          AGraphics.DrawLine(LPen, LRect.X + LR * 0.32, CY + LR * 0.30,
            LRect.X + LR * 0.82, CY + LR * 0.30);
        end;

      siSettings:
        begin
          AGraphics.DrawEllipse(LPen, CX - LR * 0.36, CY - LR * 0.36, LR * 0.72, LR * 0.72);
          AGraphics.DrawEllipse(LPen, CX - LR * 0.74, CY - LR * 0.74, LR * 1.48, LR * 1.48);
          for I := 0 to 5 do
          begin
            LAng := (I * 60.0) * Pi / 180.0;
            AGraphics.DrawLine(LPen,
              CX + Cos(LAng) * LR * 0.74, CY + Sin(LAng) * LR * 0.74,
              CX + Cos(LAng) * LR * 1.02, CY + Sin(LAng) * LR * 1.02);
          end;
        end;

      siFile:
        begin
          LPts[0] := MakePoint(CX - LR * 0.68, CY - LR * 0.92);
          LPts[1] := MakePoint(CX + LR * 0.22, CY - LR * 0.92);
          LPts[2] := MakePoint(CX + LR * 0.70, CY - LR * 0.44);
          LPts[3] := MakePoint(CX + LR * 0.70, CY + LR * 0.92);
          LPts[4] := MakePoint(CX - LR * 0.68, CY + LR * 0.92);
          AGraphics.DrawPolygon(LPen, PGPPointF(@LPts[0]), 5);
          AGraphics.DrawLine(LPen, CX - LR * 0.32, CY + LR * 0.05, CX + LR * 0.34, CY + LR * 0.05);
          AGraphics.DrawLine(LPen, CX - LR * 0.32, CY + LR * 0.42, CX + LR * 0.20, CY + LR * 0.42);
        end;

      siTruck:
        begin
          AGraphics.DrawRectangle(LPen, CX - LR * 0.95, CY - LR * 0.56, LR * 1.18, LR * 0.98);
          LPts[0] := MakePoint(CX + LR * 0.23, CY - LR * 0.32);
          LPts[1] := MakePoint(CX + LR * 0.70, CY - LR * 0.32);
          LPts[2] := MakePoint(CX + LR * 0.95, CY + LR * 0.04);
          LPts[3] := MakePoint(CX + LR * 0.95, CY + LR * 0.42);
          LPts[4] := MakePoint(CX + LR * 0.23, CY + LR * 0.42);
          AGraphics.DrawPolygon(LPen, PGPPointF(@LPts[0]), 5);
          AGraphics.DrawEllipse(LPen, CX - LR * 0.74, CY + LR * 0.34, LR * 0.44, LR * 0.44);
          AGraphics.DrawEllipse(LPen, CX + LR * 0.36, CY + LR * 0.34, LR * 0.44, LR * 0.44);
        end;

      siRocket:
        begin
          LPts[0] := MakePoint(CX + LR * 0.84, CY - LR * 0.84);
          LPts[1] := MakePoint(CX + LR * 0.52, CY + LR * 0.02);
          LPts[2] := MakePoint(CX - LR * 0.06, CY + LR * 0.46);
          LPts[3] := MakePoint(CX - LR * 0.46, CY + LR * 0.06);
          LPts[4] := MakePoint(CX - LR * 0.02, CY - LR * 0.52);
          AGraphics.DrawPolygon(LPen, PGPPointF(@LPts[0]), 5);
          AGraphics.DrawLine(LPen, CX - LR * 0.42, CY + LR * 0.42, CX - LR * 0.82, CY + LR * 0.82);
          AGraphics.DrawEllipse(LPen, CX + LR * 0.04, CY - LR * 0.30, LR * 0.30, LR * 0.30);
        end;

      siStar:
        begin
          for I := 0 to 9 do
          begin
            LAng := (-90.0 + I * 36.0) * Pi / 180.0;
            if (I mod 2) = 0 then
              LRad := LR * 0.98
            else
              LRad := LR * 0.44;
            LPts[I] := MakePoint(CX + Cos(LAng) * LRad, CY + Sin(LAng) * LRad);
          end;
          AGraphics.DrawPolygon(LPen, PGPPointF(@LPts[0]), 10);
        end;
    end;
  finally
    LPen.Free;
  end;
end;

procedure TFluiStepper.DrawStepIndicator(AGraphics: TGPGraphics; CX, CY, ADiam: Single;
  AIndex: Integer; AState: TFluiStepState; AIsHovered, AIsFocused: Boolean);
var
  LRect, LHaloRect: TGPRectF;
  LBrush: TGPSolidBrush;
  LPen: TGPPen;
  LFillColor, LBorderColor, LGlyphColor, LHaloColor: TColor;
  LAlpha: Byte;
  LStep: TFluiStepperItem;
begin
  LStep := FSteps[AIndex];
  if (not Enabled) or (not LStep.Enabled) then
    LAlpha := 130
  else
    LAlpha := 255;

  LRect := MakeRect(CX - ADiam * 0.5, CY - ADiam * 0.5, ADiam, ADiam);

  // Outer active/focus halo ring
  if (AState in [ssActive, ssLoading]) or AIsFocused then
  begin
    if AState = ssError then
      LHaloColor := FErrorColor
    else
      LHaloColor := FActiveColor;
    LHaloRect := MakeRect(LRect.X - 3.5, LRect.Y - 3.5, LRect.Width + 7.0, LRect.Height + 7.0);
    LPen := TGPPen.Create(ColorToGDIP(LHaloColor, IfThen(AIsFocused, 130, 58)), 2.5);
    try
      AGraphics.DrawEllipse(LPen, LHaloRect);
    finally
      LPen.Free;
    end;
  end;

  case AState of
    ssCompleted:
      begin
        LFillColor := FCompletedColor;
        LBorderColor := FCompletedColor;
        LGlyphColor := clWhite;
      end;
    ssActive:
      begin
        LFillColor := FActiveColor;
        LBorderColor := FActiveColor;
        LGlyphColor := clWhite;
      end;
    ssError:
      begin
        LFillColor := FErrorColor;
        LBorderColor := FErrorColor;
        LGlyphColor := clWhite;
      end;
    ssLoading:
      begin
        LFillColor := BlendWithWhite(FActiveColor, 0.12);
        LBorderColor := FActiveColor;
        LGlyphColor := FActiveColor;
      end;
  else
    begin
      if AIsHovered then
        LFillColor := FLUI_ZINC_100
      else
        LFillColor := clWhite;
      LBorderColor := FPendingColor;
      LGlyphColor := FLUI_ZINC_500;
    end;
  end;

  if AIsHovered and (AState in [ssCompleted, ssActive, ssError]) then
    LFillColor := AdjustBrightness(LFillColor, -14);

  LBrush := TGPSolidBrush.Create(ColorToGDIP(LFillColor, LAlpha));
  try
    AGraphics.FillEllipse(LBrush, LRect);
  finally
    LBrush.Free;
  end;

  LPen := TGPPen.Create(ColorToGDIP(LBorderColor, LAlpha), 1.8);
  try
    AGraphics.DrawEllipse(LPen, LRect);
  finally
    LPen.Free;
  end;

  DrawStepGlyph(AGraphics, CX, CY, ADiam, LStep.Icon, AIndex, AState, LGlyphColor);
end;

{ Style Renderers }

procedure TFluiStepper.PaintDefaultHorizontal(AGraphics: TGPGraphics);
var
  LCount, I: Integer;
  LSlotW, LCX, LCY, LDiam: Single;
  LX1, LX2, LSegFrac: Single;
  LPen: TGPPen;
  LState: TFluiStepState;
  LTextRect: TGPRectF;
  LStep: TFluiStepperItem;
  LTitleCol: TColor;
  LBadgeW, LTitleW: Single;
  LAccent, LTint: TColor;
  LBadgeText: string;
begin
  LCount := FSteps.Count;
  if LCount = 0 then
    Exit;

  LDiam := FIndicatorSize * 1.0;
  LSlotW := (ClientWidth - 16.0) / LCount;
  LCY := 10.0 + LDiam * 0.5;
  SetLength(FStepHitRects, LCount);

  // Connectors first (behind circles)
  for I := 0 to LCount - 2 do
  begin
    LX1 := 8.0 + (I + 0.5) * LSlotW + LDiam * 0.5 + 6.0;
    LX2 := 8.0 + (I + 1.5) * LSlotW - LDiam * 0.5 - 6.0;
    if LX2 > LX1 then
    begin
      LPen := TGPPen.Create(ColorToGDIP(FConnectorColor), FConnectorThickness);
      try
        LPen.SetStartCap(LineCapRound);
        LPen.SetEndCap(LineCapRound);
        AGraphics.DrawLine(LPen, LX1, LCY, LX2, LCY);
      finally
        LPen.Free;
      end;

      LSegFrac := EnsureRange(FAnimProgress - I, 0.0, 1.0);
      if ResolveStepState(I) = ssCompleted then
        LSegFrac := 1.0;
      if LSegFrac > 0.01 then
      begin
        LPen := TGPPen.Create(ColorToGDIP(FCompletedColor), FConnectorThickness);
        try
          LPen.SetStartCap(LineCapRound);
          LPen.SetEndCap(LineCapRound);
          AGraphics.DrawLine(LPen, LX1, LCY, LX1 + (LX2 - LX1) * LSegFrac, LCY);
        finally
          LPen.Free;
        end;
      end;
    end;
  end;

  // Indicators + Titles + Descriptions
  for I := 0 to LCount - 1 do
  begin
    LStep := FSteps[I];
    LState := ResolveStepState(I);
    LCX := 8.0 + (I + 0.5) * LSlotW;

    FStepHitRects[I] := Rect(
      Round(8.0 + I * LSlotW + 2),
      2,
      Round(8.0 + (I + 1) * LSlotW - 2),
      ClientHeight - 2
    );

    DrawStepIndicator(AGraphics, LCX, LCY, LDiam, I, LState,
      (FHoveredIndex = I) and CanNavigateToStep(I),
      FKeyboardFocused and (I = FActiveStepIndex));

    if LState = ssError then
      LTitleCol := FErrorColor
    else if LState in [ssActive, ssCompleted, ssLoading] then
      LTitleCol := FTitleColor
    else
      LTitleCol := FDescriptionColor;

    LTextRect := MakeRect(8.0 + I * LSlotW + 4.0, LCY + LDiam * 0.5 + 8.0,
      LSlotW - 8.0, 20.0);
    DrawTextGDIP(AGraphics, LStep.Title, LTextRect, Font.Name, 9.0, [fsBold],
      LTitleCol, 255, StringAlignmentCenter, StringAlignmentCenter, True);

    LBadgeText := LStep.BadgeText;
    if (LBadgeText = '') and LStep.Optional then
      LBadgeText := 'Opcional';

    if LBadgeText <> '' then
    begin
      if LStep.Optional and (LStep.BadgeText = '') then
      begin
        LAccent := FLUI_ZINC_500;
        LTint := FLUI_ZINC_100;
      end
      else
        GetStateColors(LState, LAccent, LTint);

      LTitleW := MeasureTextWidthGDIP(AGraphics, LBadgeText, Font.Name, 7.2, [fsBold]) + 14.0;
      DrawBadgePill(AGraphics, LCX - LTitleW * 0.5, LTextRect.Y + 21.0,
        LBadgeText, LAccent, LTint, LBadgeW);

      if LStep.Description <> '' then
      begin
        LTextRect := MakeRect(8.0 + I * LSlotW + 6.0, LTextRect.Y + 42.0,
          LSlotW - 12.0, Max(16.0, ClientHeight - (LTextRect.Y + 44.0)));
        DrawTextGDIP(AGraphics, LStep.Description, LTextRect, Font.Name, 7.8, [],
          FDescriptionColor, 255, StringAlignmentCenter, StringAlignmentNear, False);
      end;
    end
    else if LStep.Description <> '' then
    begin
      LTextRect := MakeRect(8.0 + I * LSlotW + 6.0, LTextRect.Y + 21.0,
        LSlotW - 12.0, Max(16.0, ClientHeight - (LTextRect.Y + 23.0)));
      DrawTextGDIP(AGraphics, LStep.Description, LTextRect, Font.Name, 7.8, [],
        FDescriptionColor, 255, StringAlignmentCenter, StringAlignmentNear, False);
    end;
  end;
end;

procedure TFluiStepper.PaintDefaultVertical(AGraphics: TGPGraphics);
var
  LCount, I: Integer;
  LRowH, LCX, LCY, LDiam: Single;
  LY1, LY2, LSegFrac: Single;
  LPen: TGPPen;
  LState: TFluiStepState;
  LStep: TFluiStepperItem;
  LTitleCol, LAccent, LTint: TColor;
  LTextLeft, LTextW, LTitleW, LBadgeW: Single;
  LRectF: TGPRectF;
  LBadgeText: string;
begin
  LCount := FSteps.Count;
  if LCount = 0 then
    Exit;

  LDiam := FIndicatorSize * 1.0;
  LRowH := Max(LDiam + FStepSpacing, (ClientHeight - 12.0) / LCount);
  LCX := 10.0 + LDiam * 0.5;
  SetLength(FStepHitRects, LCount);

  // Vertical connectors
  for I := 0 to LCount - 2 do
  begin
    LY1 := 8.0 + I * LRowH + LDiam + 4.0;
    LY2 := 8.0 + (I + 1) * LRowH - 4.0;
    if LY2 > LY1 then
    begin
      LPen := TGPPen.Create(ColorToGDIP(FConnectorColor), FConnectorThickness);
      try
        LPen.SetStartCap(LineCapRound);
        LPen.SetEndCap(LineCapRound);
        AGraphics.DrawLine(LPen, LCX, LY1, LCX, LY2);
      finally
        LPen.Free;
      end;

      LSegFrac := EnsureRange(FAnimProgress - I, 0.0, 1.0);
      if ResolveStepState(I) = ssCompleted then
        LSegFrac := 1.0;
      if LSegFrac > 0.01 then
      begin
        LPen := TGPPen.Create(ColorToGDIP(FCompletedColor), FConnectorThickness);
        try
          LPen.SetStartCap(LineCapRound);
          LPen.SetEndCap(LineCapRound);
          AGraphics.DrawLine(LPen, LCX, LY1, LCX, LY1 + (LY2 - LY1) * LSegFrac);
        finally
          LPen.Free;
        end;
      end;
    end;
  end;

  LTextLeft := LCX + LDiam * 0.5 + 14.0;
  LTextW := Max(60.0, ClientWidth - LTextLeft - 10.0);

  for I := 0 to LCount - 1 do
  begin
    LStep := FSteps[I];
    LState := ResolveStepState(I);
    LCY := 8.0 + I * LRowH + LDiam * 0.5;

    FStepHitRects[I] := Rect(
      4,
      Round(6.0 + I * LRowH),
      ClientWidth - 4,
      Round(6.0 + (I + 1) * LRowH - 4)
    );

    DrawStepIndicator(AGraphics, LCX, LCY, LDiam, I, LState,
      (FHoveredIndex = I) and CanNavigateToStep(I),
      FKeyboardFocused and (I = FActiveStepIndex));

    if LState = ssError then
      LTitleCol := FErrorColor
    else if LState in [ssActive, ssCompleted, ssLoading] then
      LTitleCol := FTitleColor
    else
      LTitleCol := FDescriptionColor;

    LBadgeText := LStep.BadgeText;
    if (LBadgeText = '') and LStep.Optional then
      LBadgeText := 'Opcional';

    LTitleW := Min(LTextW, MeasureTextWidthGDIP(AGraphics, LStep.Title, Font.Name, 9.2, [fsBold]) + 8.0);
    LRectF := MakeRect(LTextLeft, LCY - 16.0, LTextW, 19.0);
    DrawTextGDIP(AGraphics, LStep.Title, LRectF, Font.Name, 9.2, [fsBold],
      LTitleCol, 255, StringAlignmentNear, StringAlignmentCenter, True);

    if (LBadgeText <> '') and (LTextLeft + LTitleW + 64.0 < ClientWidth) then
    begin
      if LStep.Optional and (LStep.BadgeText = '') then
      begin
        LAccent := FLUI_ZINC_500;
        LTint := FLUI_ZINC_100;
      end
      else
        GetStateColors(LState, LAccent, LTint);

      DrawBadgePill(AGraphics, LTextLeft + LTitleW + 4.0, LCY - 15.0,
        LBadgeText, LAccent, LTint, LBadgeW);
    end;

    if LStep.Description <> '' then
    begin
      LRectF := MakeRect(LTextLeft, LCY + 4.0, LTextW, Max(18.0, LRowH - 28.0));
      DrawTextGDIP(AGraphics, LStep.Description, LRectF, Font.Name, 8.0, [],
        FDescriptionColor, 255, StringAlignmentNear, StringAlignmentNear, True);
    end;
  end;
end;

procedure TFluiStepper.PaintCirclesOnlyHorizontal(AGraphics: TGPGraphics);
var
  LCount, I: Integer;
  LDiam, LSlotW, LCY, LStartX, LTitleW, LConnX1, LConnX2, LSegFrac: Single;
  LStep: TFluiStepperItem;
  LState: TFluiStepState;
  LTitleCol: TColor;
  LPen: TGPPen;
  LRectF: TGPRectF;
begin
  LCount := FSteps.Count;
  if LCount = 0 then
    Exit;

  LDiam := Min(32.0, FIndicatorSize * 1.0);
  LSlotW := (ClientWidth - 16.0) / LCount;
  LCY := ClientHeight * 0.5;
  SetLength(FStepHitRects, LCount);

  for I := 0 to LCount - 1 do
  begin
    LStep := FSteps[I];
    LState := ResolveStepState(I);
    LStartX := 8.0 + I * LSlotW + 4.0;

    FStepHitRects[I] := Rect(
      Round(LStartX - 2),
      Round(LCY - LDiam * 0.5 - 6),
      Round(8.0 + (I + 1) * LSlotW - 4),
      Round(LCY + LDiam * 0.5 + 6)
    );

    DrawStepIndicator(AGraphics, LStartX + LDiam * 0.5, LCY, LDiam, I, LState,
      (FHoveredIndex = I) and CanNavigateToStep(I),
      FKeyboardFocused and (I = FActiveStepIndex));

    if LState = ssError then
      LTitleCol := FErrorColor
    else if LState in [ssActive, ssCompleted, ssLoading] then
      LTitleCol := FTitleColor
    else
      LTitleCol := FDescriptionColor;

    LTitleW := Min(LSlotW - LDiam - 34.0,
      MeasureTextWidthGDIP(AGraphics, LStep.Title, Font.Name, 8.6, [fsBold]) + 4.0);
    LRectF := MakeRect(LStartX + LDiam + 6.0, LCY - 11.0, Max(20.0, LTitleW), 22.0);
    DrawTextGDIP(AGraphics, LStep.Title, LRectF, Font.Name, 8.6, [fsBold],
      LTitleCol, 255, StringAlignmentNear, StringAlignmentCenter, True);

    if I < LCount - 1 then
    begin
      LConnX1 := LRectF.X + LRectF.Width + 6.0;
      LConnX2 := 8.0 + (I + 1) * LSlotW - 2.0;
      if LConnX2 > LConnX1 + 4.0 then
      begin
        LPen := TGPPen.Create(ColorToGDIP(FConnectorColor), FConnectorThickness);
        try
          LPen.SetStartCap(LineCapRound);
          LPen.SetEndCap(LineCapRound);
          AGraphics.DrawLine(LPen, LConnX1, LCY, LConnX2, LCY);
        finally
          LPen.Free;
        end;

        LSegFrac := EnsureRange(FAnimProgress - I, 0.0, 1.0);
        if LState = ssCompleted then
          LSegFrac := 1.0;
        if LSegFrac > 0.01 then
        begin
          LPen := TGPPen.Create(ColorToGDIP(FCompletedColor), FConnectorThickness);
          try
            LPen.SetStartCap(LineCapRound);
            LPen.SetEndCap(LineCapRound);
            AGraphics.DrawLine(LPen, LConnX1, LCY, LConnX1 + (LConnX2 - LConnX1) * LSegFrac, LCY);
          finally
            LPen.Free;
          end;
        end;
      end;
    end;
  end;
end;

procedure TFluiStepper.PaintCirclesOnlyVertical(AGraphics: TGPGraphics);
var
  LCount, I: Integer;
  LDiam, LRowH, LCX, LCY, LY1, LY2, LSegFrac: Single;
  LStep: TFluiStepperItem;
  LState: TFluiStepState;
  LTitleCol: TColor;
  LPen: TGPPen;
  LRectF: TGPRectF;
begin
  LCount := FSteps.Count;
  if LCount = 0 then
    Exit;

  LDiam := Min(30.0, FIndicatorSize * 1.0);
  LRowH := Max(LDiam + 12.0, (ClientHeight - 8.0) / LCount);
  LCX := 10.0 + LDiam * 0.5;
  SetLength(FStepHitRects, LCount);

  for I := 0 to LCount - 2 do
  begin
    LY1 := 4.0 + I * LRowH + LDiam + 3.0;
    LY2 := 4.0 + (I + 1) * LRowH - 3.0;
    if LY2 > LY1 then
    begin
      LPen := TGPPen.Create(ColorToGDIP(FConnectorColor), FConnectorThickness);
      try
        LPen.SetStartCap(LineCapRound);
        LPen.SetEndCap(LineCapRound);
        AGraphics.DrawLine(LPen, LCX, LY1, LCX, LY2);
      finally
        LPen.Free;
      end;

      LSegFrac := EnsureRange(FAnimProgress - I, 0.0, 1.0);
      if ResolveStepState(I) = ssCompleted then
        LSegFrac := 1.0;
      if LSegFrac > 0.01 then
      begin
        LPen := TGPPen.Create(ColorToGDIP(FCompletedColor), FConnectorThickness);
        try
          LPen.SetStartCap(LineCapRound);
          LPen.SetEndCap(LineCapRound);
          AGraphics.DrawLine(LPen, LCX, LY1, LCX, LY1 + (LY2 - LY1) * LSegFrac);
        finally
          LPen.Free;
        end;
      end;
    end;
  end;

  for I := 0 to LCount - 1 do
  begin
    LStep := FSteps[I];
    LState := ResolveStepState(I);
    LCY := 4.0 + I * LRowH + LDiam * 0.5;

    FStepHitRects[I] := Rect(4, Round(LCY - LDiam * 0.5 - 3),
      ClientWidth - 4, Round(LCY + LDiam * 0.5 + 3));

    DrawStepIndicator(AGraphics, LCX, LCY, LDiam, I, LState,
      (FHoveredIndex = I) and CanNavigateToStep(I),
      FKeyboardFocused and (I = FActiveStepIndex));

    if LState = ssError then
      LTitleCol := FErrorColor
    else if LState in [ssActive, ssCompleted, ssLoading] then
      LTitleCol := FTitleColor
    else
      LTitleCol := FDescriptionColor;

    LRectF := MakeRect(LCX + LDiam * 0.5 + 12.0, LCY - 11.0,
      Max(40.0, ClientWidth - (LCX + LDiam * 0.5 + 20.0)), 22.0);
    DrawTextGDIP(AGraphics, LStep.Title, LRectF, Font.Name, 9.0, [fsBold],
      LTitleCol, 255, StringAlignmentNear, StringAlignmentCenter, True);
  end;
end;

procedure TFluiStepper.PaintProgressBarHorizontal(AGraphics: TGPGraphics);
var
  LCount, I: Integer;
  LBarH, LGap, LSegW, LX, LFillFrac: Single;
  LBarRect, LFillRect, LTextRect: TGPRectF;
  LPath: TGPGraphicsPath;
  LBrush: TGPSolidBrush;
  LPen: TGPPen;
  LState: TFluiStepState;
  LStep: TFluiStepperItem;
  LBarColor, LTitleCol: TColor;
  LTagText: string;
begin
  LCount := FSteps.Count;
  if LCount = 0 then
    Exit;

  LGap := Max(6.0, FStepSpacing * 0.65);
  LBarH := Max(5.0, FConnectorThickness * 2.2);
  LSegW := (ClientWidth - 16.0 - (LCount - 1) * LGap) / LCount;
  SetLength(FStepHitRects, LCount);

  for I := 0 to LCount - 1 do
  begin
    LStep := FSteps[I];
    LState := ResolveStepState(I);
    LX := 8.0 + I * (LSegW + LGap);

    FStepHitRects[I] := Rect(Round(LX), 4, Round(LX + LSegW), ClientHeight - 4);

    LBarRect := MakeRect(LX, 10.0, LSegW, LBarH);
    LPath := CreateRoundRectPath(LBarRect, LBarH * 0.5);
    try
      LBrush := TGPSolidBrush.Create(ColorToGDIP(FConnectorColor));
      try
        AGraphics.FillPath(LBrush, LPath);
      finally
        LBrush.Free;
      end;
    finally
      LPath.Free;
    end;

    LFillFrac := 0.0;
    LBarColor := FConnectorColor;
    case LState of
      ssCompleted:
        begin
          LFillFrac := 1.0;
          LBarColor := FCompletedColor;
        end;
      ssActive, ssLoading:
        begin
          LFillFrac := EnsureRange(FAnimProgress - I + 1.0, 0.25, 1.0);
          LBarColor := FActiveColor;
        end;
      ssError:
        begin
          LFillFrac := 1.0;
          LBarColor := FErrorColor;
        end;
    end;

    if (FHoveredIndex = I) and CanNavigateToStep(I) and (LState = ssPending) then
    begin
      LFillFrac := 1.0;
      LBarColor := FLUI_ZINC_300;
    end;

    if LFillFrac > 0.01 then
    begin
      LFillRect := MakeRect(LX, 10.0, LSegW * LFillFrac, LBarH);
      LPath := CreateRoundRectPath(LFillRect, LBarH * 0.5);
      try
        LBrush := TGPSolidBrush.Create(ColorToGDIP(LBarColor));
        try
          AGraphics.FillPath(LBrush, LPath);
        finally
          LBrush.Free;
        end;
      finally
        LPath.Free;
      end;
    end;

    if FKeyboardFocused and (I = FActiveStepIndex) then
    begin
      LPath := CreateRoundRectPath(MakeRect(LX - 2.0, 6.0, LSegW + 4.0, ClientHeight - 12.0), 6.0);
      try
        LPen := TGPPen.Create(ColorToGDIP(FActiveColor, 120), 1.4);
        try
          AGraphics.DrawPath(LPen, LPath);
        finally
          LPen.Free;
        end;
      finally
        LPath.Free;
      end;
    end;

    LTagText := Format('ETAPA %d', [I + 1]);
    if LStep.Optional then
      LTagText := LTagText + ' • OPCIONAL';
    LTextRect := MakeRect(LX, 10.0 + LBarH + 7.0, LSegW, 14.0);
    if LState = ssError then
      DrawTextGDIP(AGraphics, LTagText, LTextRect, Font.Name, 7.0, [fsBold],
        FErrorColor, 255, StringAlignmentNear, StringAlignmentCenter, True)
    else if LState in [ssActive, ssLoading] then
      DrawTextGDIP(AGraphics, LTagText, LTextRect, Font.Name, 7.0, [fsBold],
        FActiveColor, 255, StringAlignmentNear, StringAlignmentCenter, True)
    else if LState = ssCompleted then
      DrawTextGDIP(AGraphics, LTagText, LTextRect, Font.Name, 7.0, [fsBold],
        FCompletedColor, 255, StringAlignmentNear, StringAlignmentCenter, True)
    else
      DrawTextGDIP(AGraphics, LTagText, LTextRect, Font.Name, 7.0, [fsBold],
        FLUI_ZINC_400, 255, StringAlignmentNear, StringAlignmentCenter, True);

    if LState = ssError then
      LTitleCol := FErrorColor
    else if LState in [ssActive, ssCompleted, ssLoading] then
      LTitleCol := FTitleColor
    else
      LTitleCol := FDescriptionColor;

    LTextRect := MakeRect(LX, 10.0 + LBarH + 22.0, LSegW, 19.0);
    DrawTextGDIP(AGraphics, LStep.Title, LTextRect, Font.Name, 9.0, [fsBold],
      LTitleCol, 255, StringAlignmentNear, StringAlignmentCenter, True);

    if LStep.Description <> '' then
    begin
      LTextRect := MakeRect(LX, 10.0 + LBarH + 41.0, LSegW, Max(16.0, ClientHeight - (10.0 + LBarH + 44.0)));
      DrawTextGDIP(AGraphics, LStep.Description, LTextRect, Font.Name, 7.8, [],
        FDescriptionColor, 255, StringAlignmentNear, StringAlignmentNear, True);
    end;
  end;
end;

procedure TFluiStepper.PaintProgressBarVertical(AGraphics: TGPGraphics);
var
  LCount, I: Integer;
  LBarW, LGap, LSegH, LY: Single;
  LBarRect, LTextRect: TGPRectF;
  LPath: TGPGraphicsPath;
  LBrush: TGPSolidBrush;
  LState: TFluiStepState;
  LStep: TFluiStepperItem;
  LBarColor, LTitleCol: TColor;
begin
  LCount := FSteps.Count;
  if LCount = 0 then
    Exit;

  LGap := Max(6.0, FStepSpacing * 0.5);
  LBarW := Max(5.0, FConnectorThickness * 2.0);
  LSegH := (ClientHeight - 12.0 - (LCount - 1) * LGap) / LCount;
  SetLength(FStepHitRects, LCount);

  for I := 0 to LCount - 1 do
  begin
    LStep := FSteps[I];
    LState := ResolveStepState(I);
    LY := 6.0 + I * (LSegH + LGap);

    FStepHitRects[I] := Rect(4, Round(LY), ClientWidth - 4, Round(LY + LSegH));

    case LState of
      ssCompleted: LBarColor := FCompletedColor;
      ssActive, ssLoading: LBarColor := FActiveColor;
      ssError: LBarColor := FErrorColor;
    else
      LBarColor := FConnectorColor;
    end;

    LBarRect := MakeRect(10.0, LY + 2.0, LBarW, Max(12.0, LSegH - 4.0));
    LPath := CreateRoundRectPath(LBarRect, LBarW * 0.5);
    try
      LBrush := TGPSolidBrush.Create(ColorToGDIP(LBarColor));
      try
        AGraphics.FillPath(LBrush, LPath);
      finally
        LBrush.Free;
      end;
    finally
      LPath.Free;
    end;

    if LState = ssError then
      LTitleCol := FErrorColor
    else if LState in [ssActive, ssCompleted, ssLoading] then
      LTitleCol := FTitleColor
    else
      LTitleCol := FDescriptionColor;

    LTextRect := MakeRect(10.0 + LBarW + 12.0, LY + 2.0,
      Max(60.0, ClientWidth - (10.0 + LBarW + 20.0)), 19.0);
    DrawTextGDIP(AGraphics, LStep.Title, LTextRect, Font.Name, 9.0, [fsBold],
      LTitleCol, 255, StringAlignmentNear, StringAlignmentCenter, True);

    if LStep.Description <> '' then
    begin
      LTextRect := MakeRect(10.0 + LBarW + 12.0, LY + 22.0,
        Max(60.0, ClientWidth - (10.0 + LBarW + 20.0)), Max(16.0, LSegH - 24.0));
      DrawTextGDIP(AGraphics, LStep.Description, LTextRect, Font.Name, 7.8, [],
        FDescriptionColor, 255, StringAlignmentNear, StringAlignmentNear, True);
    end;
  end;
end;

procedure TFluiStepper.PaintCardsHorizontal(AGraphics: TGPGraphics);
var
  LCount, I: Integer;
  LGap, LCardW, LX, LDiam, LBadgeW: Single;
  LCardRect, LTextRect: TGPRectF;
  LPath: TGPGraphicsPath;
  LBrush: TGPSolidBrush;
  LPen: TGPPen;
  LStep: TFluiStepperItem;
  LState: TFluiStepState;
  LBgColor, LBorderCol, LTitleCol, LAccent, LTint: TColor;
  LBorderW: Single;
  LBadgeText: string;
begin
  LCount := FSteps.Count;
  if LCount = 0 then
    Exit;

  LGap := Max(8.0, FStepSpacing * 0.75);
  LCardW := (ClientWidth - 12.0 - (LCount - 1) * LGap) / LCount;
  LDiam := Min(32.0, FIndicatorSize * 1.0);
  SetLength(FStepHitRects, LCount);

  for I := 0 to LCount - 1 do
  begin
    LStep := FSteps[I];
    LState := ResolveStepState(I);
    LX := 6.0 + I * (LCardW + LGap);
    LCardRect := MakeRect(LX, 6.0, LCardW, ClientHeight - 12.0);
    FStepHitRects[I] := Rect(Round(LCardRect.X), Round(LCardRect.Y),
      Round(LCardRect.X + LCardRect.Width), Round(LCardRect.Y + LCardRect.Height));

    GetStateColors(LState, LAccent, LTint);
    LBorderW := 1.0;
    case LState of
      ssActive, ssLoading:
        begin
          LBgColor := LTint;
          LBorderCol := FActiveColor;
          LBorderW := 1.6;
        end;
      ssError:
        begin
          LBgColor := LTint;
          LBorderCol := FErrorColor;
          LBorderW := 1.6;
        end;
      ssCompleted:
        begin
          LBgColor := clWhite;
          LBorderCol := BlendWithWhite(FCompletedColor, 0.45);
          LBorderW := 1.2;
        end;
    else
      begin
        LBgColor := clWhite;
        LBorderCol := FLUI_ZINC_200;
      end;
    end;

    if (FHoveredIndex = I) and CanNavigateToStep(I) and (LState <> ssActive) then
      LBgColor := FLUI_ZINC_50;

    LPath := CreateRoundRectPath(LCardRect, FRounding * 1.0);
    try
      LBrush := TGPSolidBrush.Create(ColorToGDIP(LBgColor));
      try
        AGraphics.FillPath(LBrush, LPath);
      finally
        LBrush.Free;
      end;
      LPen := TGPPen.Create(ColorToGDIP(LBorderCol), LBorderW);
      try
        AGraphics.DrawPath(LPen, LPath);
      finally
        LPen.Free;
      end;
    finally
      LPath.Free;
    end;

    // Indicator circle on top-left inside card
    DrawStepIndicator(AGraphics,
      LCardRect.X + 12.0 + LDiam * 0.5,
      LCardRect.Y + LCardRect.Height * 0.5,
      LDiam, I, LState,
      (FHoveredIndex = I) and CanNavigateToStep(I),
      FKeyboardFocused and (I = FActiveStepIndex));

    LBadgeText := LStep.BadgeText;
    if (LBadgeText = '') and LStep.Optional then
      LBadgeText := 'Opcional';

    if LBadgeText <> '' then
    begin
      LBadgeW := MeasureTextWidthGDIP(AGraphics, LBadgeText, Font.Name, 7.2, [fsBold]) + 14.0;
      if LCardRect.Width > LDiam + LBadgeW + 38.0 then
        DrawBadgePill(AGraphics, LCardRect.X + LCardRect.Width - LBadgeW - 10.0,
          LCardRect.Y + 10.0, LBadgeText, LAccent, LTint, LBadgeW)
      else
        LBadgeW := 0;
    end
    else
      LBadgeW := 0;

    if LState = ssError then
      LTitleCol := FErrorColor
    else if LState in [ssActive, ssCompleted, ssLoading] then
      LTitleCol := FTitleColor
    else
      LTitleCol := FDescriptionColor;

    LTextRect := MakeRect(
      LCardRect.X + 20.0 + LDiam,
      LCardRect.Y + 10.0,
      Max(40.0, LCardRect.Width - LDiam - LBadgeW - 32.0),
      20.0
    );
    DrawTextGDIP(AGraphics, LStep.Title, LTextRect, Font.Name, 9.0, [fsBold],
      LTitleCol, 255, StringAlignmentNear, StringAlignmentCenter, True);

    if LStep.Description <> '' then
    begin
      LTextRect := MakeRect(
        LCardRect.X + 20.0 + LDiam,
        LCardRect.Y + 31.0,
        Max(40.0, LCardRect.Width - LDiam - 30.0),
        Max(18.0, LCardRect.Height - 38.0)
      );
      DrawTextGDIP(AGraphics, LStep.Description, LTextRect, Font.Name, 7.8, [],
        FDescriptionColor, 255, StringAlignmentNear, StringAlignmentNear, True);
    end;
  end;
end;

procedure TFluiStepper.PaintCardsVertical(AGraphics: TGPGraphics);
var
  LCount, I: Integer;
  LGap, LCardH, LY, LDiam, LBadgeW: Single;
  LCardRect, LTextRect: TGPRectF;
  LPath: TGPGraphicsPath;
  LBrush: TGPSolidBrush;
  LPen: TGPPen;
  LStep: TFluiStepperItem;
  LState: TFluiStepState;
  LBgColor, LBorderCol, LTitleCol, LAccent, LTint: TColor;
  LBorderW: Single;
  LBadgeText: string;
begin
  LCount := FSteps.Count;
  if LCount = 0 then
    Exit;

  LGap := Max(8.0, FStepSpacing * 0.5);
  LCardH := (ClientHeight - 12.0 - (LCount - 1) * LGap) / LCount;
  LDiam := Min(30.0, Min(FIndicatorSize * 1.0, LCardH - 14.0));
  SetLength(FStepHitRects, LCount);

  for I := 0 to LCount - 1 do
  begin
    LStep := FSteps[I];
    LState := ResolveStepState(I);
    LY := 6.0 + I * (LCardH + LGap);
    LCardRect := MakeRect(6.0, LY, ClientWidth - 12.0, LCardH);
    FStepHitRects[I] := Rect(Round(LCardRect.X), Round(LCardRect.Y),
      Round(LCardRect.X + LCardRect.Width), Round(LCardRect.Y + LCardRect.Height));

    GetStateColors(LState, LAccent, LTint);
    LBorderW := 1.0;
    case LState of
      ssActive, ssLoading:
        begin
          LBgColor := LTint;
          LBorderCol := FActiveColor;
          LBorderW := 1.6;
        end;
      ssError:
        begin
          LBgColor := LTint;
          LBorderCol := FErrorColor;
          LBorderW := 1.6;
        end;
      ssCompleted:
        begin
          LBgColor := clWhite;
          LBorderCol := BlendWithWhite(FCompletedColor, 0.45);
          LBorderW := 1.2;
        end;
    else
      begin
        LBgColor := clWhite;
        LBorderCol := FLUI_ZINC_200;
      end;
    end;

    LPath := CreateRoundRectPath(LCardRect, FRounding * 1.0);
    try
      LBrush := TGPSolidBrush.Create(ColorToGDIP(LBgColor));
      try
        AGraphics.FillPath(LBrush, LPath);
      finally
        LBrush.Free;
      end;
      LPen := TGPPen.Create(ColorToGDIP(LBorderCol), LBorderW);
      try
        AGraphics.DrawPath(LPen, LPath);
      finally
        LPen.Free;
      end;
    finally
      LPath.Free;
    end;

    DrawStepIndicator(AGraphics,
      LCardRect.X + 12.0 + LDiam * 0.5,
      LCardRect.Y + LCardRect.Height * 0.5,
      LDiam, I, LState,
      (FHoveredIndex = I) and CanNavigateToStep(I),
      FKeyboardFocused and (I = FActiveStepIndex));

    LBadgeText := LStep.BadgeText;
    if (LBadgeText = '') and LStep.Optional then
      LBadgeText := 'Opcional';

    if LBadgeText <> '' then
    begin
      LBadgeW := MeasureTextWidthGDIP(AGraphics, LBadgeText, Font.Name, 7.2, [fsBold]) + 14.0;
      DrawBadgePill(AGraphics, LCardRect.X + LCardRect.Width - LBadgeW - 10.0,
        LCardRect.Y + (LCardRect.Height - 18.0) * 0.5, LBadgeText, LAccent, LTint, LBadgeW);
    end
    else
      LBadgeW := 0;

    if LState = ssError then
      LTitleCol := FErrorColor
    else if LState in [ssActive, ssCompleted, ssLoading] then
      LTitleCol := FTitleColor
    else
      LTitleCol := FDescriptionColor;

    LTextRect := MakeRect(LCardRect.X + 22.0 + LDiam, LCardRect.Y + 6.0,
      Max(40.0, LCardRect.Width - LDiam - LBadgeW - 36.0), 19.0);
    DrawTextGDIP(AGraphics, LStep.Title, LTextRect, Font.Name, 9.0, [fsBold],
      LTitleCol, 255, StringAlignmentNear, StringAlignmentCenter, True);

    if LStep.Description <> '' then
    begin
      LTextRect := MakeRect(LCardRect.X + 22.0 + LDiam, LCardRect.Y + 25.0,
        Max(40.0, LCardRect.Width - LDiam - LBadgeW - 36.0), Max(14.0, LCardRect.Height - 30.0));
      DrawTextGDIP(AGraphics, LStep.Description, LTextRect, Font.Name, 7.8, [],
        FDescriptionColor, 255, StringAlignmentNear, StringAlignmentNear, True);
    end;
  end;
end;

procedure TFluiStepper.PaintDots(AGraphics: TGPGraphics);
var
  LCount, I: Integer;
  LDotD, LPillLen, LGap, LTotalLen, LPos, LX, LY, LW, LH: Single;
  LRect: TGPRectF;
  LPath: TGPGraphicsPath;
  LBrush: TGPSolidBrush;
  LPen: TGPPen;
  LState: TFluiStepState;
  LCol: TColor;
  LCaption: string;
begin
  LCount := FSteps.Count;
  if LCount = 0 then
    Exit;

  LDotD := 10.0;
  LPillLen := 28.0;
  LGap := 10.0;
  SetLength(FStepHitRects, LCount);

  if FOrientation = soHorizontal then
  begin
    LTotalLen := (LCount - 1) * (LDotD + LGap) + LPillLen;
    LPos := (ClientWidth - LTotalLen) * 0.5;
    LY := (ClientHeight - 24.0) * 0.5;
    if LY < 10.0 then
      LY := (ClientHeight - LDotD) * 0.5;

    for I := 0 to LCount - 1 do
    begin
      LState := ResolveStepState(I);
      if LState in [ssActive, ssLoading] then
        LW := LPillLen
      else
        LW := LDotD;

      case LState of
        ssCompleted: LCol := FCompletedColor;
        ssActive, ssLoading: LCol := FActiveColor;
        ssError: LCol := FErrorColor;
      else
        LCol := FPendingColor;
      end;

      if (FHoveredIndex = I) and CanNavigateToStep(I) and (LState = ssPending) then
        LCol := FLUI_ZINC_400;

      LRect := MakeRect(LPos, LY, LW, LDotD);
      FStepHitRects[I] := Rect(Round(LPos - 4), Round(LY - 6),
        Round(LPos + LW + 4), Round(LY + LDotD + 6));

      LPath := CreateRoundRectPath(LRect, LDotD * 0.5);
      try
        LBrush := TGPSolidBrush.Create(ColorToGDIP(LCol));
        try
          AGraphics.FillPath(LBrush, LPath);
        finally
          LBrush.Free;
        end;
        if FKeyboardFocused and (I = FActiveStepIndex) then
        begin
          LPen := TGPPen.Create(ColorToGDIP(FActiveColor, 130), 2.0);
          try
            AGraphics.DrawPath(LPen, LPath);
          finally
            LPen.Free;
          end;
        end;
      finally
        LPath.Free;
      end;

      LPos := LPos + LW + LGap;
    end;

    if (FActiveStepIndex >= 0) and (FActiveStepIndex < LCount) and (ClientHeight >= 40) then
    begin
      LCaption := Format('Etapa %d de %d — %s', [
        FActiveStepIndex + 1, LCount, FSteps[FActiveStepIndex].Title
      ]);
      LRect := MakeRect(8.0, LY + LDotD + 8.0, ClientWidth - 16.0, 18.0);
      DrawTextGDIP(AGraphics, LCaption, LRect, Font.Name, 8.2, [fsBold],
        FDescriptionColor, 255, StringAlignmentCenter, StringAlignmentCenter, True);
    end;
  end
  else
  begin
    LTotalLen := (LCount - 1) * (LDotD + LGap) + LPillLen;
    LPos := (ClientHeight - LTotalLen) * 0.5;
    LX := 16.0;

    for I := 0 to LCount - 1 do
    begin
      LState := ResolveStepState(I);
      if LState in [ssActive, ssLoading] then
        LH := LPillLen
      else
        LH := LDotD;

      case LState of
        ssCompleted: LCol := FCompletedColor;
        ssActive, ssLoading: LCol := FActiveColor;
        ssError: LCol := FErrorColor;
      else
        LCol := FPendingColor;
      end;

      LRect := MakeRect(LX, LPos, LDotD, LH);
      FStepHitRects[I] := Rect(Round(LX - 4), Round(LPos - 4),
        ClientWidth - 4, Round(LPos + LH + 4));

      LPath := CreateRoundRectPath(LRect, LDotD * 0.5);
      try
        LBrush := TGPSolidBrush.Create(ColorToGDIP(LCol));
        try
          AGraphics.FillPath(LBrush, LPath);
        finally
          LBrush.Free;
        end;
      finally
        LPath.Free;
      end;

      LRect := MakeRect(LX + LDotD + 10.0, LPos - 4.0, ClientWidth - (LX + LDotD + 16.0), LH + 8.0);
      DrawTextGDIP(AGraphics, FSteps[I].Title, LRect, Font.Name, 8.5,
        [fsBold], IfThen(LState in [ssActive, ssCompleted, ssLoading], FTitleColor, FDescriptionColor),
        255, StringAlignmentNear, StringAlignmentCenter, True);

      LPos := LPos + LH + LGap;
    end;
  end;
end;

procedure TFluiStepper.Paint;
var
  LBuffer: TBitmap;
  LGraphics: TGPGraphics;
  LBgBrush: TGPSolidBrush;
  LEmptyRect: TGPRectF;
begin
  if (ClientWidth <= 2) or (ClientHeight <= 2) then
    Exit;

  LBuffer := TBitmap.Create;
  try
    LBuffer.PixelFormat := pf32bit;
    LBuffer.SetSize(ClientWidth, ClientHeight);

    LGraphics := TGPGraphics.Create(LBuffer.Canvas.Handle);
    try
      LGraphics.SetSmoothingMode(SmoothingModeAntiAlias);
      LGraphics.SetTextRenderingHint(TextRenderingHintClearTypeGridFit);

      LBgBrush := TGPSolidBrush.Create(ColorToGDIP(Color));
      try
        LGraphics.FillRectangle(LBgBrush, 0, 0, ClientWidth, ClientHeight);
      finally
        LBgBrush.Free;
      end;

      if FSteps.Count = 0 then
      begin
        SetLength(FStepHitRects, 0);
        LEmptyRect := MakeRect(8.0, 8.0, ClientWidth - 16.0, ClientHeight - 16.0);
        DrawTextGDIP(LGraphics, 'Adicione etapas via propriedade Steps ou AddStep(...).',
          LEmptyRect, Font.Name, 8.8, [], FLUI_ZINC_400, 255,
          StringAlignmentCenter, StringAlignmentCenter, True);
      end
      else
      begin
        case FStyle of
          stDefault:
            if FOrientation = soHorizontal then
              PaintDefaultHorizontal(LGraphics)
            else
              PaintDefaultVertical(LGraphics);
          stCirclesOnly:
            if FOrientation = soHorizontal then
              PaintCirclesOnlyHorizontal(LGraphics)
            else
              PaintCirclesOnlyVertical(LGraphics);
          stProgressBar:
            if FOrientation = soHorizontal then
              PaintProgressBarHorizontal(LGraphics)
            else
              PaintProgressBarVertical(LGraphics);
          stCards:
            if FOrientation = soHorizontal then
              PaintCardsHorizontal(LGraphics)
            else
              PaintCardsVertical(LGraphics);
          stDots:
            PaintDots(LGraphics);
        end;
      end;
    finally
      LGraphics.Free;
    end;

    Canvas.Draw(0, 0, LBuffer);
  finally
    LBuffer.Free;
  end;
end;

procedure TFluiStepper.Resize;
begin
  inherited Resize;
  Invalidate;
end;

function TFluiStepper.HitTestStep(X, Y: Integer): Integer;
var
  I: Integer;
  LPt: TPoint;
begin
  Result := -1;
  LPt := Point(X, Y);
  for I := 0 to High(FStepHitRects) do
    if PtInRect(FStepHitRects[I], LPt) then
      Exit(I);
end;

procedure TFluiStepper.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  LIdx: Integer;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if (Button <> mbLeft) or (not Enabled) then
    Exit;

  if CanFocus and (not Focused) then
    SetFocus;

  LIdx := HitTestStep(X, Y);
  if (LIdx >= 0) and (LIdx < FSteps.Count) then
  begin
    if Assigned(FOnStepClick) then
      FOnStepClick(Self, LIdx);
    if FAllowClickNavigation then
      InternalGoToStep(LIdx, True);
  end;
end;

procedure TFluiStepper.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  LIdx: Integer;
begin
  inherited MouseMove(Shift, X, Y);
  LIdx := HitTestStep(X, Y);
  if LIdx <> FHoveredIndex then
  begin
    FHoveredIndex := LIdx;
    if FAllowClickNavigation and (LIdx >= 0) and CanNavigateToStep(LIdx) then
      Cursor := crHandPoint
    else
      Cursor := crDefault;
    Invalidate;
  end;
end;

procedure TFluiStepper.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited KeyDown(Key, Shift);
  if (not Enabled) or (FSteps.Count = 0) then
    Exit;

  case Key of
    VK_LEFT, VK_UP:
      begin
        PrevStep;
        Key := 0;
      end;
    VK_RIGHT, VK_DOWN:
      begin
        if FAllowJumpAhead or (FActiveStepIndex < FMaxReachedIndex) then
          GoToStep(FActiveStepIndex + 1)
        else
          NextStep;
        Key := 0;
      end;
    VK_HOME:
      begin
        GoToStep(0);
        Key := 0;
      end;
    VK_END:
      begin
        if FAllowJumpAhead then
          GoToStep(FSteps.Count - 1);
        Key := 0;
      end;
    VK_RETURN, VK_SPACE:
      begin
        NextStep;
        Key := 0;
      end;
  end;
end;

procedure TFluiStepper.DoEnter;
begin
  inherited DoEnter;
  FKeyboardFocused := True;
  Invalidate;
end;

procedure TFluiStepper.DoExit;
begin
  inherited DoExit;
  FKeyboardFocused := False;
  Invalidate;
end;

procedure TFluiStepper.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  if FHoveredIndex <> -1 then
  begin
    FHoveredIndex := -1;
    Cursor := crDefault;
    Invalidate;
  end;
end;

procedure TFluiStepper.CMEnabledChanged(var Message: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TFluiStepper.CMFontChanged(var Message: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TFluiStepper.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

procedure TFluiStepper.WMGetDlgCode(var Message: TWMGetDlgCode);
begin
  inherited;
  Message.Result := Message.Result or DLGC_WANTARROWS;
end;

{ Public Helper Methods }

function TFluiStepper.AddStep(const ATitle, ADescription: string;
  AIcon: TFluiStepIcon; AOptional: Boolean; const ABadgeText: string;
  AState: TFluiStepState): TFluiStepperItem;
begin
  Result := FSteps.Add;
  Result.Title := ATitle;
  Result.Description := ADescription;
  Result.Icon := AIcon;
  Result.Optional := AOptional;
  Result.BadgeText := ABadgeText;
  Result.State := AState;
  UpdateTimerState;
  Invalidate;
end;

function TFluiStepper.NextStep: Boolean;
begin
  Result := False;
  if FSteps.Count = 0 then
    Exit;

  if IsLastStep then
  begin
    FSteps[FActiveStepIndex].State := ssCompleted;
    Invalidate;
    if Assigned(FOnFinish) then
      FOnFinish(Self);
    Exit(True);
  end;

  if FSteps[FActiveStepIndex].State in [ssError, ssLoading] then
    FSteps[FActiveStepIndex].State := ssAuto;

  Result := InternalGoToStep(FActiveStepIndex + 1, False);
end;

function TFluiStepper.PrevStep: Boolean;
begin
  Result := False;
  if (FSteps.Count = 0) or IsFirstStep then
    Exit;
  Result := InternalGoToStep(FActiveStepIndex - 1, False);
end;

function TFluiStepper.GoToStep(AIndex: Integer): Boolean;
begin
  Result := InternalGoToStep(AIndex, False);
end;

procedure TFluiStepper.CompleteCurrentStep;
begin
  if (FActiveStepIndex >= 0) and (FActiveStepIndex < FSteps.Count) then
    FSteps[FActiveStepIndex].State := ssCompleted;
  NextStep;
end;

procedure TFluiStepper.SetStepError(AIndex: Integer; AIsError: Boolean);
begin
  if (AIndex < 0) or (AIndex >= FSteps.Count) then
    Exit;
  if AIsError then
    FSteps[AIndex].State := ssError
  else
    FSteps[AIndex].State := ssAuto;
  UpdateTimerState;
  Invalidate;
end;

procedure TFluiStepper.SetStepLoading(AIndex: Integer; AIsLoading: Boolean);
begin
  if (AIndex < 0) or (AIndex >= FSteps.Count) then
    Exit;
  if AIsLoading then
    FSteps[AIndex].State := ssLoading
  else
    FSteps[AIndex].State := ssAuto;
  UpdateTimerState;
  Invalidate;
end;

procedure TFluiStepper.Reset;
var
  I: Integer;
begin
  FSteps.BeginUpdate;
  try
    for I := 0 to FSteps.Count - 1 do
      FSteps[I].State := ssAuto;
  finally
    FSteps.EndUpdate;
  end;
  FActiveStepIndex := 0;
  FMaxReachedIndex := 0;
  StartProgressAnimation(0.0);
  UpdateTimerState;
  Invalidate;
  if (FSteps.Count > 0) and Assigned(FOnStepChange) then
    FOnStepChange(Self, 0);
end;

function TFluiStepper.IsFirstStep: Boolean;
begin
  Result := FActiveStepIndex <= 0;
end;

function TFluiStepper.IsLastStep: Boolean;
begin
  Result := (FSteps.Count = 0) or (FActiveStepIndex >= FSteps.Count - 1);
end;

function TFluiStepper.ProgressPercent: Integer;
var
  I, LCompleted: Integer;
begin
  if FSteps.Count = 0 then
    Exit(0);
  LCompleted := 0;
  for I := 0 to FSteps.Count - 1 do
    if ResolveStepState(I) = ssCompleted then
      Inc(LCompleted);
  Result := Round((LCompleted / FSteps.Count) * 100.0);
end;

{ Property Setters }

procedure TFluiStepper.SetSteps(const Value: TFluiStepperItems);
begin
  FSteps.Assign(Value);
end;

procedure TFluiStepper.SetActiveStepIndex(const Value: Integer);
var
  LClamped: Integer;
begin
  if FSteps.Count = 0 then
    LClamped := 0
  else
    LClamped := EnsureRange(Value, 0, FSteps.Count - 1);

  if FActiveStepIndex <> LClamped then
  begin
    FActiveStepIndex := LClamped;
    if FActiveStepIndex > FMaxReachedIndex then
      FMaxReachedIndex := FActiveStepIndex;
    StartProgressAnimation(FActiveStepIndex * 1.0);
    UpdateTimerState;
    Invalidate;
  end;
end;

procedure TFluiStepper.SetOrientation(const Value: TFluiStepperOrientation);
begin
  if FOrientation <> Value then
  begin
    FOrientation := Value;
    Invalidate;
  end;
end;

procedure TFluiStepper.SetStyle(const Value: TFluiStepperStyle);
begin
  if FStyle <> Value then
  begin
    FStyle := Value;
    Invalidate;
  end;
end;

procedure TFluiStepper.SetIndicatorSize(const Value: Integer);
var
  LClamped: Integer;
begin
  LClamped := EnsureRange(Value, 20, 64);
  if FIndicatorSize <> LClamped then
  begin
    FIndicatorSize := LClamped;
    Invalidate;
  end;
end;

procedure TFluiStepper.SetConnectorThickness(const Value: Single);
var
  LClamped: Single;
begin
  LClamped := EnsureRange(Value, 1.0, 8.0);
  if Abs(FConnectorThickness - LClamped) > 0.01 then
  begin
    FConnectorThickness := LClamped;
    Invalidate;
  end;
end;

procedure TFluiStepper.SetStepSpacing(const Value: Integer);
var
  LClamped: Integer;
begin
  LClamped := EnsureRange(Value, 4, 48);
  if FStepSpacing <> LClamped then
  begin
    FStepSpacing := LClamped;
    Invalidate;
  end;
end;

procedure TFluiStepper.SetRounding(const Value: Integer);
var
  LClamped: Integer;
begin
  LClamped := EnsureRange(Value, 0, 24);
  if FRounding <> LClamped then
  begin
    FRounding := LClamped;
    Invalidate;
  end;
end;

procedure TFluiStepper.SetAllowClickNavigation(const Value: Boolean);
begin
  FAllowClickNavigation := Value;
end;

procedure TFluiStepper.SetAllowJumpAhead(const Value: Boolean);
begin
  FAllowJumpAhead := Value;
end;

procedure TFluiStepper.SetAnimateTransitions(const Value: Boolean);
begin
  if FAnimateTransitions <> Value then
  begin
    FAnimateTransitions := Value;
    if not FAnimateTransitions then
      FAnimProgress := FTargetProgress;
    UpdateTimerState;
    Invalidate;
  end;
end;

procedure TFluiStepper.SetActiveColor(const Value: TColor);
begin
  if FActiveColor <> Value then
  begin
    FActiveColor := Value;
    Invalidate;
  end;
end;

procedure TFluiStepper.SetCompletedColor(const Value: TColor);
begin
  if FCompletedColor <> Value then
  begin
    FCompletedColor := Value;
    Invalidate;
  end;
end;

procedure TFluiStepper.SetPendingColor(const Value: TColor);
begin
  if FPendingColor <> Value then
  begin
    FPendingColor := Value;
    Invalidate;
  end;
end;

procedure TFluiStepper.SetErrorColor(const Value: TColor);
begin
  if FErrorColor <> Value then
  begin
    FErrorColor := Value;
    Invalidate;
  end;
end;

procedure TFluiStepper.SetConnectorColor(const Value: TColor);
begin
  if FConnectorColor <> Value then
  begin
    FConnectorColor := Value;
    Invalidate;
  end;
end;

procedure TFluiStepper.SetTitleColor(const Value: TColor);
begin
  if FTitleColor <> Value then
  begin
    FTitleColor := Value;
    Invalidate;
  end;
end;

procedure TFluiStepper.SetDescriptionColor(const Value: TColor);
begin
  if FDescriptionColor <> Value then
  begin
    FDescriptionColor := Value;
    Invalidate;
  end;
end;

end.
