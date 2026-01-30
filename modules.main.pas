unit modules.main;

interface

uses
  System.SysUtils,
  System.Classes,
  Web.HTTPApp,
  Web.Stencils,
  Vcl.Graphics,
  Vcl.Imaging.jpeg,
  modules.graphproducer;


type TUserRecord = class
  private
    FUserName: string;
    FJobTitle: string;
  public
    // Note that only public/published properties will be surfaced/reachable by WebStencils
    property UserName: string read FUserName write FUserName;
    property JobTitle: string read FJobTitle write FJobTitle;
end;


type
  TWebModule1 = class(TWebModule)
    WebStencilsEngine: TWebStencilsEngine;
    WebFileDispatcher: TWebFileDispatcher;
    procedure WebModuleCreate(Sender: TObject);
    procedure WebStencilsEngineValue(Sender: TObject; const AObjectName, APropName: string; var AValue: string; var AHandled: Boolean);
    procedure WebFileDispatcherBeforeDispatch(Sender: TObject; const AFileName: string; Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
  private
    FResourcesPath: string;  // Where can we find the stylesheet and other extras?
    FUserRecord: TUserRecord;
    FBSVisuals: TGraphVisualsSet;
    FPCVisuals: TGraphVisualsSet;
    procedure SetGraphVisuals;
    procedure CreateSpecialValues;
    procedure HandleImageRequest(const PFilename: string; Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
    procedure GetBestSellerGraph(PRequest: TWebRequest; PResponse: TWebResponse; var PHandled: Boolean);
    procedure GetPeopleChart(PRequest: TWebRequest; PResponse: TWebResponse; var PHandled: Boolean);
    procedure GetStatsChart(PGraphType: TGraphType; PRequest: TWebRequest; PResponse: TWebResponse; var PHandled: Boolean);
  end;


var
  WebModuleClass: TComponentClass = TWebModule1;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses
  System.IOUtils, // Needed for path manipulation
  Utils.Logger,
  Utils.Config,
  helpers.imagehandler;

{$R *.dfm}

procedure TWebModule1.CreateSpecialValues;
var
  BinaryPath,
  DefaultResourcesPath: string;
begin
  // Determine platform-specific defaults
  BinaryPath := TPath.GetDirectoryName(ParamStr(0));
{$IFDEF MSWINDOWS}
  DefaultResourcesPath := TPath.Combine(BinaryPath, '..' + PathDelim + '..' + PathDelim);
{$ELSE}
  DefaultResourcesPath := BinaryPath;
{$ENDIF}

  // Resolve resources path (INI > Environment > Default)
  FResourcesPath := TAppConfig.ReadString('Paths', 'ResourcesPath', DefaultResourcesPath, 'APP_RESOURCES_PATH');
  WebStencilsEngine.RootDirectory := TPath.Combine(FResourcesPath, 'html');
  WebFileDispatcher.RootDirectory := WebStencilsEngine.RootDirectory;

  WebStencilsEngine.AddVar('env', nil, false,
                            function (AVar: TWebStencilsDataVar; const APropName: string; var AValue: string): Boolean
                            begin
                              if APropName = 'app_name' then
                                AValue := 'WebStencils demo'
                              else if APropName = 'edition' then
                                AValue := 'WebBroker Delphi' {$IFDEF CONTAINER} + ' in Docker' {$ENDIF}
                              else if APropName = 'company' then
                                Avalue := 'Embarcadero'
                              else if APropName = 'resource' then
                                AValue := ''
                              else if APropName = 'is_rad_server' then
                                AValue := 'False'
                              else if APropName = 'debug' then
                                Avalue := {$IFDEF DEBUG} 'True' {$ELSE} 'False' {$ENDIF}
                              else
                              begin
                                Result := False;
                                Exit;
                              end;
                              Result := True;
                            end);

  WebStencilsEngine.AddVar('earnings', nil, false,
                            function (AVar: TWebStencilsDataVar; const APropName: string; var AValue: string): Boolean
                            begin
                              ////////////////////////////////////////////////////////////////////////////////
                              // The values in here would actually be drawn from your datamodel or source...
                              ////////////////////////////////////////////////////////////////////////////////
                              Result := True;
                              if APropName = 'total' then
                                AValue := '569,544'
                              else if APropName = 'fashion' then
                                AValue := '277,940'
                              else if APropName = 'beauty' then
                                Avalue := '291,604'
                              else if APropName = 'currency' then
                                Avalue := '$' // of course you would localise this
                              else
                                Result := False;
                            end);

  // Here's how to add an automatic object/class reference
  // You would refer to it in the HTML like so: @userrecord.UserName @userrecord.JobTitle etc etc
  // The benefit of this if you add additional properties you can pick them up in the HTML
  //
  // In real use you would have this kind of value stored in a separate mondule or drawing
  // it from a data controller / query / table
  FUserRecord := TUserRecord.Create;
  FUserRecord.UserName := 'Ian Barker';
  FUserRecord.JobTitle := 'Developer Advocate';
  // Note that this form of AddVar will automatically manage the freeing of the class - so you should not do it.
  WebStencilsEngine.AddVar('userrecord', FUserRecord);

  // By adding these two classes we can get our web templates to use the names and colors we have defined in our
  // code in the HTML
  // Like so: @bestsellervisuals.visuals.title
  //
  // Note that their lifespan is controlled by the WebStencils engine, so you don't need to explicitly free them
  WebStencilsEngine.AddVar('bestsellervisuals', FBSVisuals);
  WebStencilsEngine.AddVar('userbreakdownvisuals', FPCVisuals);
end;

procedure TWebModule1.GetBestSellerGraph(PRequest: TWebRequest; PResponse: TWebResponse; var PHandled: Boolean);
begin
  // Create an image in memory (for demonstration; you can load from a file instead)
  GetStatsChart(chartBestSeller, PRequest, PResponse, PHandled);
end;

procedure TWebModule1.GetPeopleChart(PRequest: TWebRequest; PResponse: TWebResponse; var PHandled: Boolean);
begin
  // Create an image in memory (for demonstration; you can load from a file instead)
  GetStatsChart(chartPeopleChart, PRequest, PResponse, PHandled);
end;

procedure TWebModule1.GetStatsChart(PGraphType: TGraphType; PRequest: TWebRequest; PResponse: TWebResponse; var PHandled: Boolean);
var
  JPGImage: TJPEGImage;
  LMessage: String;
begin
  // Create a an image in memory (for demonstration; you can load from a file instead)
  PHandled := False; // Assume failure and allow default behavior if it does fail
  JPGImage := TJPEGImage.Create;
  try
    case PGraphType of
      chartBestSeller:
        begin
          var FBData: TGraphSeries := TGraphSeries.Create;
          try
            FBData.Values.Clear;
            FBData.Values.Add('Week 1', [450, 475, 425, 490]);
            FBData.Values.Add('Week 2', [390, 410, 420, 435]);
            FBData.Values.Add('Week 3', [460, 525, 520, 565]);
            FBData.Values.Add('Week 4', [450, 475, 425, 490]);
            GraphProducer.GetBestSellerGraph(1280, 400, JPGImage, FBSVisuals, FBData);
          finally
            FreeAndNil(FBData);
          end;
        end;
      chartPeopleChart:
          GraphProducer.GetPeopleChart(410, 310, JPGImage, FPCVisuals);
    else
      raise Exception.Create('Uknown chart type passed to GetStatsChart');
    end;
    ImageProvider.ReturnImageFromGraphic(JPGImage, PRequest, PResponse, PHandled, LMessage);
  finally
    FreeAndNil(JPGImage);
  end;
end;

procedure TWebModule1.HandleImageRequest(const PFilename: string; Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
var
  LMessage, LImagePath: String;
begin
  // Specify the path to your image file
  LImagePath := TPath.Combine(WebStencilsEngine.RootDirectory, 'static\img\' + PFilename);
  if not ImageProvider.ReturnImageFromFile(LImagePath, Request, Response, Handled, LMessage) then
    Logger.Info(LMessage);
end;

procedure TWebModule1.SetGraphVisuals;

  procedure AddVisual(AVisualSet: TGraphVisualsSet; AColor: TColor; ATitle: string; PValue: integer);
  begin
    var LVisuals: TGraphVisuals;
    LVisuals := TGraphVisuals.Create;
    LVisuals.Color := AColor;
    LVisuals.Title := ATitle;
    LVisuals.Value := PValue;
    AVisualSet.Visuals.Add(LVisuals);
  end;

begin
  FBSVisuals := TGraphVisualsSet.Create;
  FPCVisuals := TGraphVisualsSet.Create;

  /////////////////////////////////////////////////////////////////
  //
  // This is definitely doing it the HARD/WRONG way.
  //
  // In production you would obviously NOT do this - you would draw
  // your data from a data model or some other provider
  //
  /////////////////////////////////////////////////////////////////
  FBSVisuals.AddVisual(clNavy,   'Clothing',  -1);
  FBSVisuals.AddVisual(clOlive,  'Cosmetics', -1);
  FBSVisuals.AddVisual(clPurple, 'Others',    -1);

  FPCVisuals.AddVisual(clWebForestGreen, 'New Clients',      7);
  FPCVisuals.AddVisual(clWebDarkOrange,  'Existing Clients', 3);

  ///////////////////////////////////////////////////////////////////////
  // These values are surfaced out to the actual HTML template like so:
  //
  //  @userbreakdownvisuals.ActivePercetageString
  //
  //////////////////////////////////////////////////////////////////////
  FPCVisuals.ActivePercentage := 70;
  FPCVisuals.Avg := 7;
  FPCVisuals.Total := 10;
  FPCVisuals.ActivePercetageString := '70%';
end;

procedure TWebModule1.WebFileDispatcherBeforeDispatch(Sender: TObject;
  const AFileName: string; Request: TWebRequest; Response: TWebResponse;
  var Handled: Boolean);
begin
  if SameText(ExtractFileName(AFileName), 'profilepic.jpg') then
    HandleImageRequest('ianbarker.jpg', Request, Response, Handled)
  else
    if SameText(ExtractFileName(AFileName), 'bestseller.jpg') then
      GetBestSellerGraph(Request, Response, Handled)
    else
      if SameText(ExtractFileName(AFileName), 'peoplechart.jpg') then
        GetPeopleChart(Request, Response, Handled);
end;

procedure TWebModule1.WebModuleCreate(Sender: TObject);
begin
  SetGraphVisuals;
  CreateSpecialValues;
end;

procedure TWebModule1.WebStencilsEngineValue(Sender: TObject;
  const AObjectName, APropName: string; var AValue: string;
  var AHandled: Boolean);
begin
  // Handle dynamic system information
  if SameText(AObjectName, 'system') then
  begin
    if SameText(APropName, 'timestamp') then
      AValue := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now)
    else if SameText(APropName, 'year') then
      AValue := FormatDateTime('yyyy', Now)
    else
      AValue := Format('SYSTEM_%s_NOT_FOUND', [APropName.ToUpper]);
    AHandled := True;
  end;
end;

end.
