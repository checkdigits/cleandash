unit modules.clientanalysis;

/////////////////////////////////////////////////////
// Draws a series of stylized figures to represent
// two opposing amounts for groups of people
/////////////////////////////////////////////////////

interface

uses
  System.SysUtils, System.Classes, Vcl.Graphics, System.Types, System.Math;

type
  TClientAnalysisChart = class
  private
    FBitmap: TBitmap;
    FWidth: Integer;
    FHeight: Integer;
    FNewClientCount: Integer;
    FExistingClientCount: Integer;
    FNewClientColor: TColor;
    FExistingClientColor: TColor;
    FTitle: string;
    FShowLegend: boolean;
    FNewClientName: string;
    FExistingClientName: string;
    procedure DrawBackground;
    procedure DrawTitle;
    procedure DrawClientIcon(X, Y, Size: Integer; AColor: TColor);
    procedure DrawIcons;
    procedure DrawLegend;
  public
    constructor Create(AWidth, AHeight: Integer);
    destructor Destroy; override;

    procedure SetClientCounts(ANewClientCount, AExistingClientCount: Integer);
    procedure Generate;

    property Bitmap: TBitmap read FBitmap;
    property Title: string read FTitle write FTitle;
    property NewClientColor: TColor read FNewClientColor write FNewClientColor;
    property ExistingClientColor: TColor read FExistingClientColor write FExistingClientColor;
    property ShowLegend: boolean read FShowLegend write FShowLegend;
    property NewClientName: string read FNewClientName write FNewClientName;
    property ExistingClientName: string read FExistingClientName write FExistingClientName;
  end;

implementation

{ TClientAnalysisChart }

constructor TClientAnalysisChart.Create(AWidth, AHeight: Integer);
begin
  inherited Create;
  FBitmap := TBitmap.Create;
  FWidth := AWidth;
  FHeight := AHeight;
  FBitmap.Width := FWidth;
  FBitmap.Height := FHeight;

  FTitle := 'Client Analysis';
  FNewClientCount := 6;
  FExistingClientCount := 3;
  FNewClientColor := clWebOlive; // Olive/sage green
  FExistingClientColor := clWebNavy; // Dark blue-gray
  FExistingClientName := 'Existing Clients';
  FNewClientName := 'New Clients';
  FShowLegend := True;
end;

destructor TClientAnalysisChart.Destroy;
begin
  FBitmap.Free;
  inherited;
end;

procedure TClientAnalysisChart.SetClientCounts(ANewClientCount, AExistingClientCount: Integer);
begin
  FNewClientCount := ANewClientCount;
  FExistingClientCount := AExistingClientCount;
end;

procedure TClientAnalysisChart.DrawBackground;
begin
  FBitmap.Canvas.Brush.Color := clWhite;
  FBitmap.Canvas.Brush.Style := bsSolid;
  FBitmap.Canvas.FillRect(Rect(0, 0, FWidth, FHeight));
end;

procedure TClientAnalysisChart.DrawTitle;
begin
  FBitmap.Canvas.Font.Name := 'Segoe UI';
  FBitmap.Canvas.Font.Size := 22;
  FBitmap.Canvas.Font.Style := [fsBold];
  FBitmap.Canvas.Font.Color := clDkGray;
  FBitmap.Canvas.Brush.Style := bsClear;
  FBitmap.Canvas.TextOut(10, 20, FTitle);
end;

procedure TClientAnalysisChart.DrawClientIcon(X, Y, Size: Integer; AColor: TColor);
var
  HeadRadius: Integer;
  BodyTop, BodyBottom: Integer;
  ShoulderWidth, SkirtWidth: Integer;
  Points: array[0..4] of TPoint;
begin
  FBitmap.Canvas.Brush.Color := AColor;
  FBitmap.Canvas.Pen.Color := AColor;
  FBitmap.Canvas.Brush.Style := bsSolid;
  FBitmap.Canvas.Pen.Width := 1;

  HeadRadius := Round(Size * 0.25);

  // Draw head (circle)
  FBitmap.Canvas.Ellipse(
    X + Size div 2 - HeadRadius,
    Y,
    X + Size div 2 + HeadRadius,
    Y + HeadRadius * 2
  );

  // Body measurements
  BodyTop := Y + Round(HeadRadius * 2.3);
  BodyBottom := Y + Size;
  ShoulderWidth := Round(Size * 0.25);
  SkirtWidth := Round(Size * 0.45);

  // Draw shape (trapezoid)
  Points[0] := Point(X + Size div 2 - ShoulderWidth, BodyTop);
  Points[1] := Point(X + Size div 2 + ShoulderWidth, BodyTop);
  Points[2] := Point(X + Size div 2 + SkirtWidth, BodyBottom);
  Points[3] := Point(X + Size div 2 - SkirtWidth, BodyBottom);
  Points[4] := Points[0];

  FBitmap.Canvas.Polygon(Slice(Points, 5));
end;

procedure TClientAnalysisChart.DrawIcons;
var
  I: Integer;
  IconSize: Integer;
  StartX, StartY: Integer;
  CurrentX: Integer;
  TotalIcons: Integer;
begin
  TotalIcons := FNewClientCount + FExistingClientCount;

  // Icons are square, we want to draw so they exactly fill the image horizontally
  IconSize := FWidth div TotalIcons;
  StartY := (FHeight - IconSize) div 2; // Center the icons vertically
  StartX := 0; // Start drawing at the left of the image

  CurrentX := StartX;

  // Draw NewClient icons
  for I := 0 to Pred(FNewClientCount) do
  begin
    DrawClientIcon(CurrentX, StartY, IconSize, FNewClientColor);
    CurrentX := CurrentX + IconSize;
  end;

  // Draw ExistingClient icons
  for I := 0 to Pred(FExistingClientCount)do
  begin
    DrawClientIcon(CurrentX, StartY, IconSize, FExistingClientColor);
    CurrentX := CurrentX + IconSize;
  end;
end;


procedure TClientAnalysisChart.DrawLegend;
var
  LegendY: Integer;
  IconSize: Integer;
  NewClientX, ExistingClientX: Integer;
  TextOffset: Integer;
begin
  LegendY := 220;
  IconSize := 30;
  TextOffset := 40;

  // Calculate positions for centered legend
  NewClientX := FWidth div 2 - 130;
  ExistingClientX := FWidth div 2 + 30;

  // Draw NewClient legend
  DrawClientIcon(NewClientX, LegendY, IconSize, FNewClientColor);

  FBitmap.Canvas.Font.Name := 'Segoe UI';
  FBitmap.Canvas.Font.Size := 11;
  FBitmap.Canvas.Font.Style := [];
  FBitmap.Canvas.Font.Color := clGray;
  FBitmap.Canvas.Brush.Style := bsClear;
  FBitmap.Canvas.TextOut(NewClientX + TextOffset, LegendY + 8, FNewClientName);

  // Draw ExistingClient legend
  DrawClientIcon(ExistingClientX, LegendY, IconSize, FExistingClientColor);
  FBitmap.Canvas.Brush.Style := bsClear;
  FBitmap.Canvas.TextOut(ExistingClientX + TextOffset, LegendY + 8, FExistingClientName);
end;

procedure TClientAnalysisChart.Generate;
begin
  DrawBackground;
  DrawTitle;
  DrawIcons;
  if ShowLegend then DrawLegend;
end;

end.
