unit modules.linegraph;

/////////////////////////////////////////////////////
// Draws a lines to represent a series
/////////////////////////////////////////////////////

interface

uses
  System.SysUtils, System.Classes, Vcl.Graphics, System.Types,
  System.Generics.Collections, System.Math,
  modules.graphtypes;



type
  TLineSeriesData = class
  private
    FName: string;
    FColor: TColor;
    FValues: TGraphValues;
  public
    constructor Create(const AName: string; AColor: TColor; const AValues:  TGraphValues);
    property Name: string read FName;
    property Color: TColor read FColor;
    property Values: TGraphValues read FValues;
  end;

  TLineGraph = class
  private
    FBitmap: TBitmap;
    FTitle: string;
    FWidth: Integer;
    FHeight: Integer;
    FMarginLeft: Integer;
    FMarginRight: Integer;
    FMarginTop: Integer;
    FMarginBottom: Integer;
    FSeries: TObjectList<TLineSeriesData>;
    FXLabels: TArray<string>;
    FMinValue: Double;
    FMaxValue: Double;
    FShowLegend: boolean;
    procedure DrawBackground;
    procedure DrawTitle;
    procedure DrawGrid;
    procedure DrawAxes;
    procedure DrawSeries;
    procedure DrawLegend;
    procedure CalculateMinMax;
    function ValueToY(AValue: Double): Integer;
    function IndexToX(AIndex: Integer): Integer;
  public
    constructor Create(AWidth, AHeight: Integer);
    destructor Destroy; override;

    procedure AddSeries(const AName: string; AColor: TColor; const AValues: TGraphValues);
    procedure SetXLabels(const ALabels: TArray<string>);
    procedure Generate;

    property Bitmap: TBitmap read FBitmap;
    property Title: string read FTitle write FTitle;
    property ShowLegend: boolean read FShowLegend write FShowLegend;
  end;

implementation

{ TLineSeriesData }

constructor TLineSeriesData.Create(const AName: string; AColor: TColor; const AValues: TGraphValues);
begin
  inherited Create;
  FName := AName;
  FColor := AColor;
  FValues := AValues;
end;

{ TLineGraph }

constructor TLineGraph.Create(AWidth, AHeight: Integer);
begin
  inherited Create;
  FBitmap := TBitmap.Create;
  FWidth := AWidth;
  FHeight := AHeight;
  FBitmap.Width := FWidth;
  FBitmap.Height := FHeight;

  FMarginLeft := 60;
  FMarginRight := 40;
  FMarginTop := 80;
  FMarginBottom := 80;

  FSeries := TObjectList<TLineSeriesData>.Create(True);
  FTitle := 'Chart Title';
  FShowLegend := True;
end;

destructor TLineGraph.Destroy;
begin
  FSeries.Free;
  FBitmap.Free;
  inherited;
end;

procedure TLineGraph.AddSeries(const AName: string; AColor: TColor; const AValues: TGraphValues);
begin
  FSeries.Add(TLineSeriesData.Create(AName, AColor, AValues));
end;

procedure TLineGraph.SetXLabels(const ALabels: TArray<string>);
begin
  FXLabels := ALabels;
end;

procedure TLineGraph.CalculateMinMax;
var
  Serie: TLineSeriesData;
  Value: Double;
  RoundedMin, RoundedMax: Integer;
begin
  if FSeries.Count = 0 then
  begin
    FMinValue := 0;
    FMaxValue := 100;
    Exit;
  end;

  FMinValue := MaxDouble;
  FMaxValue := -MaxDouble;

  for Serie in FSeries do
    for Value in Serie.Values do
    begin
      if Value < FMinValue then FMinValue := Value;
      if Value > FMaxValue then FMaxValue := Value;
    end;

  // Round to nice numbers
  RoundedMin := Floor(FMinValue / 50) * 50;
  RoundedMax := Ceil(FMaxValue / 50) * 50;

  FMinValue := RoundedMin;
  FMaxValue := RoundedMax;
end;

function TLineGraph.ValueToY(AValue: Double): Integer;
var
  PlotHeight: Integer;
  Ratio: Double;
begin
  PlotHeight := FHeight - FMarginTop - FMarginBottom;
  Ratio := (AValue - FMinValue) / (FMaxValue - FMinValue);
  Result := FHeight - FMarginBottom - Round(Ratio * PlotHeight);
end;

function TLineGraph.IndexToX(AIndex: Integer): Integer;
var
  PlotWidth: Integer;
  NumPoints: Integer;
begin
  PlotWidth := FWidth - FMarginLeft - FMarginRight;
  NumPoints := Length(FXLabels);
  if NumPoints <= 1 then
    Result := FMarginLeft
  else
    Result := FMarginLeft + Round((AIndex / (NumPoints - 1)) * PlotWidth);
end;

procedure TLineGraph.DrawBackground;
begin
  FBitmap.Canvas.Brush.Color := clWhite;
  FBitmap.Canvas.Brush.Style := bsSolid;
  FBitmap.Canvas.FillRect(Rect(0, 0, FWidth, FHeight));
end;

procedure TLineGraph.DrawTitle;
begin
  FBitmap.Canvas.Font.Name := 'Segoe UI';
  FBitmap.Canvas.Font.Size := 18;
  FBitmap.Canvas.Font.Style := [fsBold];
  FBitmap.Canvas.Font.Color := clBlack;
  FBitmap.Canvas.Brush.Style := bsClear;
  FBitmap.Canvas.TextOut(20, 20, FTitle);
end;

procedure TLineGraph.DrawGrid;
var
  I, Y: Integer;
  NumLines: Integer;
  Step: Double;
  Value: Double;
  S: string;
begin
  NumLines := 6;
  Step := (FMaxValue - FMinValue) / (NumLines - 1);

  FBitmap.Canvas.Pen.Color := clSilver;
  FBitmap.Canvas.Pen.Width := 1;
  FBitmap.Canvas.Font.Size := 9;
  FBitmap.Canvas.Font.Style := [];
  FBitmap.Canvas.Font.Color := clDkGray;

  for I := 0 to Pred(NumLines) do
  begin
    Value := FMinValue + (I * Step);
    Y := ValueToY(Value);

    // Draw horizontal grid line
    FBitmap.Canvas.MoveTo(FMarginLeft, Y);
    FBitmap.Canvas.LineTo(FWidth - FMarginRight, Y);

    // Draw Y-axis label
    S := IntToStr(Round(Value));
    FBitmap.Canvas.TextOut(10, Y - 8, S);
  end;
end;

procedure TLineGraph.DrawAxes;
var
  I, X: Integer;
begin
  // Draw X-axis labels
  FBitmap.Canvas.Font.Size := 10;
  FBitmap.Canvas.Font.Color := clBlack;
  FBitmap.Canvas.Brush.Style := bsClear;

  for I := 0 to Pred(Length(FXLabels)) do
  begin
    X := IndexToX(I);
    FBitmap.Canvas.TextOut(X - 20, FHeight - FMarginBottom + 10, FXLabels[I]);
  end;
end;

procedure TLineGraph.DrawSeries;
var
  Serie: TLineSeriesData;
  I: Integer;
  X, Y: Integer;
begin
  for Serie in FSeries do
  begin
    FBitmap.Canvas.Pen.Color := Serie.Color;
    FBitmap.Canvas.Pen.Width := 3;
    FBitmap.Canvas.Pen.Style := psSolid;

    for I := 0 to Pred(Length(Serie.Values))  do
    begin
      X := IndexToX(I);
      Y := ValueToY(Serie.Values[I]);

      if I = 0 then
        FBitmap.Canvas.MoveTo(X, Y)
      else
      begin
        FBitmap.Canvas.LineTo(X, Y);
      end;
    end;
  end;
end;

procedure TLineGraph.DrawLegend;
var
  I: Integer;
  Serie: TLineSeriesData;
  X, Y: Integer;
begin
  X := FWidth div 2 - 150;
  Y := FHeight - 50;

  FBitmap.Canvas.Font.Size := 10;
  FBitmap.Canvas.Font.Style := [];
  FBitmap.Canvas.Brush.Style := bsClear;

  for I := 0 to Pred(FSeries.Count) do
  begin
    Serie := FSeries[I];

    // Draw line
    FBitmap.Canvas.Pen.Color := Serie.Color;
    FBitmap.Canvas.Pen.Width := 3;
    FBitmap.Canvas.MoveTo(X, Y + 5);
    FBitmap.Canvas.LineTo(X + 30, Y + 5);

    // Draw text
    FBitmap.Canvas.Font.Color := Serie.Color;
    FBitmap.Canvas.TextOut(X + 40, Y, Serie.Name);

    X := X + 120;
  end;
end;

procedure TLineGraph.Generate;
begin
  CalculateMinMax;
  DrawBackground;
  DrawGrid;
  DrawTitle;
  DrawSeries;
  DrawAxes;
  if ShowLegend then DrawLegend;
end;

end.
