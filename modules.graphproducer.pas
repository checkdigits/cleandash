unit modules.graphproducer;

interface
uses
  VCL.Graphics,
  System.Generics.Collections,
  modules.graphtypes;


type TGraphType = (chartBestSeller, chartPeopleChart);

type TGraphSeries = class
  private
    FValues: TSeriesValues;
  public
    constructor Create;
    destructor Destroy; override;
    property Values: TSeriesValues read FValues write FValues;
end;

type TGraphVisuals = class
  private
    FColor: TColor;
    FTitle: string;
    FValue: integer;
    function GetWebColor: string;
  public
    constructor Create;
    property Color:    TColor  read FColor write FColor;
    property Title:    string  read FTitle write FTitle;
    property WebColor: string  read GetWebColor;
    property Value:    integer read FValue write FValue;
end;

type TGraphVisualsList = TList<TGraphVisuals>;

type
  TGraphVisualsSet = class
  private
    FVisuals: TGraphVisualsList;
    FActivePercentage: integer;
    FAvg: integer;
    FTotal: integer;
    FActivePercetageString: string;
  public
    constructor Create;
    destructor Destroy; override;
    property   Visuals: TGraphVisualsList    read FVisuals;
    property   ActivePercentage: integer     read FActivePercentage      write FActivePercentage;
    property   Avg: integer                  read FAvg                   write FAvg;
    property   Total: integer                read FTotal                 write FTotal;
    property   ActivePercetageString: string read FActivePercetageString write FActivePercetageString;
    procedure  AddVisual(AColor: TColor; ATitle: string; PValue: integer);
  end;


type
  TGraphProducer = class
  public
    constructor Create;
    destructor Destroy; override;
    procedure  GetBestSellerGraph(const PWidth, PHeight: integer; PGraphic: TGraphic; PGraphVisualsSet: TGraphVisualsSet; PGraphSeries: TGraphSeries);
    procedure  GetPeopleChart(const PWidth, PHeight: integer; PGraphic: TGraphic; GraphVisualsSet: TGraphVisualsSet);
  end;

var
  GraphProducer: TGraphProducer;


implementation
uses
  System.Classes,
  System.SysUtils,
  Vcl.Imaging.jpeg,
  modules.linegraph,
  modules.clientanalysis;

{ TMyClassGraphProducer }
constructor TGraphProducer.Create;
begin
  inherited;
end;

destructor TGraphProducer.Destroy;
begin
  inherited;
end;

procedure TGraphProducer.GetBestSellerGraph(const PWidth, PHeight: integer; PGraphic: TGraphic; PGraphVisualsSet: TGraphVisualsSet; PGraphSeries: TGraphSeries);
var
  Graph: TLineGraph;
  LVisuals: TGraphVisuals;

  procedure LocalAddSeries(ANumber: integer; const AValues: TGraphValues);
  begin
    if ANumber < PGraphVisualsSet.Visuals.Count then
    begin
      LVisuals := PGraphVisualsSet.Visuals.Items[ANumber];
      Graph.AddSeries(LVisuals.Title, LVisuals.Color, AValues);
    end;
  end;

begin
  Graph := TLineGraph.Create(PWidth, PHeight);
  try
    Graph.Title := '';
    Graph.ShowLegend := False;  // We let the template show a legend
    var LIndex: integer := 0;
    for var LValue in PGraphSeries.Values do
    begin
      LocalAddSeries(LIndex, LValue.Value);
      Inc(LIndex);
    end;

    // Set X-axis labels
    Graph.SetXLabels(PGraphSeries.Values.Keys.ToArray);

    // Generate the graph
    Graph.Generate;
    PGraphic.Assign(Graph.Bitmap);
  finally
    FreeAndNil(Graph);
  end;
end;

procedure TGraphProducer.GetPeopleChart(const PWidth, PHeight: integer; PGraphic: TGraphic; GraphVisualsSet: TGraphVisualsSet);
var
  Chart: TClientAnalysisChart;
begin
  // Produce a "Client Analysis" analysis chart
  Chart := TClientAnalysisChart.Create(PWidth, PHeight);
  try
    Chart.Title := '';  // Let the HTML show the chart title
    Chart.ShowLegend := False;  // We let the template show a legend
    if GraphVisualsSet.Visuals.Count > 1 then
    begin
      Chart.SetClientCounts(GraphVisualsSet.Visuals.Items[0].Value, GraphVisualsSet.Visuals.Items[1].Value);
      Chart.NewClientColor      := GraphVisualsSet.Visuals.Items[0].Color;
      Chart.NewClientName       := GraphVisualsSet.Visuals.Items[0].Title;
      Chart.ExistingClientName  := GraphVisualsSet.Visuals.Items[1].Title;
      Chart.ExistingClientColor := GraphVisualsSet.Visuals.Items[1].Color;
    end;
    Chart.Generate;
    PGraphic.Assign(Chart.Bitmap);
  finally
    FreeAndNil(Chart);
  end;
end;


{ TGraphVisualsSet }
procedure TGraphVisualsSet.AddVisual(AColor: TColor; ATitle: string; PValue: integer);
begin
  var LVisuals: TGraphVisuals;
  LVisuals := TGraphVisuals.Create;
  LVisuals.Color := AColor;
  LVisuals.Title := ATitle;
  LVisuals.Value := PValue;
  Visuals.Add(LVisuals);
end;

constructor TGraphVisualsSet.Create;
begin
  inherited Create;
  FVisuals := TGraphVisualsList.Create;
  FActivePercentage := 0;
  FAvg := 0;
  FTotal := 0;
  ActivePercetageString := '0%';
end;

destructor TGraphVisualsSet.Destroy;
begin
  FVisuals.Free;
  inherited;
end;

constructor TGraphVisuals.Create;
begin
  inherited;
end;

function TGraphVisuals.GetWebColor: string;
var
  R, G, B: Byte;

  procedure GetRGBComponents(AColor: TColor; out R, G, B: Byte);
  var
    Color: TColor;
  begin
    Color := ColorToRGB(AColor);
    R := Color and $FF;
    G := (Color shr 8) and $FF;
    B := (Color shr 16) and $FF;
  end;

begin
  // Returns our color property in a manner suitable for use in HTML
  var LColorRGB: TColor := ColorToRGB(FColor);
  GetRGBComponents(LColorRGB, R, G, B);
  Result := Format('#%.2x%.2x%.2x', [R, G, B]);
end;

{ TGraphSeries }

constructor TGraphSeries.Create;
begin
  inherited;
  FValues := TSeriesValues.Create;
end;

destructor TGraphSeries.Destroy;
begin
  FreeAndNil(FValues);
  inherited;
end;

initialization
  GraphProducer := TGraphProducer.Create;

finalization
  FreeAndNil(GraphProducer);

end.


