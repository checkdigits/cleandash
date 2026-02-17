unit modules.graphdataprovider;

interface

uses modules.graphproducer;

type TChartDataProvider = class
  public
    procedure GetChartVisuals(PVisualSet: TGraphVisualsSet; PGraphType: TGraphType);
    procedure GetLineChartData(PData: TGraphSeries);
end;

implementation
uses
  VCL.Graphics,
  System.SysUtils;


procedure TChartDataProvider.GetChartVisuals(PVisualSet: TGraphVisualsSet; PGraphType: TGraphType);

  procedure AddVisual(AVisualSet: TGraphVisualsSet; AColor: TColor; ATitle: string; PValue: integer);
  begin
    var LVisuals   := TGraphVisuals.Create;
    LVisuals.Color := AColor;
    LVisuals.Title := ATitle;
    LVisuals.Value := PValue;
    AVisualSet.Visuals.Add(LVisuals);
  end;

begin
  if PGraphType = chartBestSeller then
  begin
    PVisualSet.AddVisual(clNavy,   'Clothing',  -1);
    PVisualSet.AddVisual(clOlive,  'Cosmetics', -1);
    PVisualSet.AddVisual(clPurple, 'Others',    -1);
  end
  else
    begin
      PVisualSet.AddVisual(clWebForestGreen, 'New Clients',      7);
      PVisualSet.AddVisual(clWebDarkOrange,  'Existing Clients', 3);
      PVisualSet.ActivePercentage := 70;
      PVisualSet.Avg := 7;
      PVisualSet.Total := 10;
      PVisualSet.ActivePercetageString := '70%';
    end;
end;

procedure TChartDataProvider.GetLineChartData(PData: TGraphSeries);
begin
  PData.Values.Clear;
  PData.Values.Add('Week 1', [450, 475, 425, 490]);
  PData.Values.Add('Week 2', [390, 410, 420, 435]);
  PData.Values.Add('Week 3', [460, 525, 520, 565]);
  PData.Values.Add('Week 4', [450, 475, 425, 490]);
end;


end.
