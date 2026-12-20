unit forms.mainform;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, VCLTee.TeCanvas,
  VCLTee.TeeEdiGrad, Vcl.Imaging.pngimage, Vcl.ExtCtrls, ES.NinePatch,
  Vcl.TitleBarCtrls, RzPanel, Vcl.Imaging.jpeg, ES.BaseControls, ES.Shapes,
  RzCmboBx, VCLTee.TeEngine, VCLTee.Series, VCLTee.TeeProcs, VCLTee.Chart,
  System.Actions, Vcl.ActnList, modules.graphproducer, helpers.imagehandler, System.IOUtils;

type
  TOfFOnValue = (IsOff, IsOn);


type
  TMainForm = class(TForm)
    MenuPanel: TRzPanel;
    Image1: TImage;
    Panel1: TPanel;
    Panel2: TPanel;
    Label1: TLabel;
    Label2: TLabel;
    Shape1: TShape;
    Image2: TImage;
    Label3: TLabel;
    pnl11: TRzPanel;
    shp11: TEsShape;
    lb11: TLabel;
    pnl0: TRzPanel;
    shp0: TEsShape;
    lb0: TLabel;
    TitleBarPanel1: TTitleBarPanel;
    RzPanel5: TRzPanel;
    UserImage: TImage;
    UserShape: TEsShape;
    img0: TEsNinePatchImage;
    img11: TEsNinePatchImage;
    Edit1: TEdit;
    Image3: TImage;
    RzPanel6: TRzPanel;
    DashPanel: TPanel;
    Label17: TLabel;
    ClientAnalysisImage: TImage;
    Image6: TImage;
    lb13: TLabel;
    pnl10: TRzPanel;
    shp10: TEsShape;
    lb10: TLabel;
    img10: TEsNinePatchImage;
    pnl9: TRzPanel;
    shp9: TEsShape;
    lb9: TLabel;
    img9: TEsNinePatchImage;
    pnl8: TRzPanel;
    shp8: TEsShape;
    lb8: TLabel;
    img8: TEsNinePatchImage;
    pnl7: TRzPanel;
    shp7: TEsShape;
    lb7: TLabel;
    img7: TEsNinePatchImage;
    pnl6: TRzPanel;
    shp6: TEsShape;
    lb6: TLabel;
    img6: TEsNinePatchImage;
    pnl5: TRzPanel;
    shp5: TEsShape;
    lb5: TLabel;
    img5: TEsNinePatchImage;
    pnl4: TRzPanel;
    shp4: TEsShape;
    lb4: TLabel;
    img4: TEsNinePatchImage;
    pnl3: TRzPanel;
    shp3: TEsShape;
    lb3: TLabel;
    img3: TEsNinePatchImage;
    pnl2: TRzPanel;
    shp2: TEsShape;
    lb2: TLabel;
    img2: TEsNinePatchImage;
    pnl1: TRzPanel;
    shp1: TEsShape;
    lb1: TLabel;
    img1: TEsNinePatchImage;
    ActionList1: TActionList;
    MEnter: TAction;
    MLeave: TAction;
    MClick: TAction;
    EarningsPanel: TRzPanel;
    Label14: TLabel;
    lb12: TLabel;
    RzPanel2: TRzPanel;
    EsShape1: TEsShape;
    RzGroupBox2: TRzGroupBox;
    Label8: TLabel;
    Label9: TLabel;
    Label10: TLabel;
    RzGroupBox1: TRzGroupBox;
    Label6: TLabel;
    Label7: TLabel;
    Label19: TLabel;
    RzGroupBox3: TRzGroupBox;
    Label11: TLabel;
    Label12: TLabel;
    Label20: TLabel;
    Label16: TLabel;
    RzComboBox1: TRzComboBox;
    BestsellingProductImage: TImage;
    BestSellingPanel: TPanel;
    ClientAnalysisPanel: TPanel;
    ClientAnalysisLegend: TPanel;
    CADot1: TShape;
    CALabel1: TLabel;
    CADot2: TShape;
    CALabel2: TLabel;
    BestSellingLegend: TPanel;
    BSDot3: TShape;
    BSLabel3: TLabel;
    BSDot1: TShape;
    BSLabel1: TLabel;
    BSDot2: TShape;
    BSLabel2: TLabel;
    Label4: TLabel;
    procedure MEnterExecute(Sender: TObject);
    procedure MLeaveExecute(Sender: TObject);
    procedure MClickExecute(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
     FCurrentTab: integer;
     procedure ApplyEffect(const PSuffix: integer; const OffOn: TOfFOnValue);
     procedure WMSysCommand(var Msg: TWMSysCommand); message WM_SYSCOMMAND;
     procedure UpdateActiveTab;

     procedure SetupCharts;
     procedure GetStatsChart(PImage: TImage; PGraphType: TGraphType);
     procedure SetChartVisuals(PVisualSet: TGraphVisualsSet; PGraphType: TGraphType);
  end;

var
  MainForm: TMainForm;

implementation


{$R *.dfm}

uses modules.graphdataprovider;

const
  cStartColorOn        = $002F3F2F;
  cEndColorOn          = $002E3E2E;
  cStartColorOff       = $00333333;
  cEndColorOff         = $00333333;
  cStartColorHighlight = $003D4A2A;
  cEndColorHighlight   = $00477469;

procedure TMainForm.ApplyEffect(const PSuffix: integer; const OffOn: TOfFOnValue);
begin
  // Makes the button font and panel background react if the mouse is over it and
  // reverses it when the mouse moves away. This is so we can apply some Opacity
  // and a cool graduated fill to the panel/button/label when we hover our mouse over it.
  // This method relies on the controls being named in a specific way. In production you
  // you will quickly find this tying of UI to code to be a little unweildy especially
  // if your UI changes frequently. Subsequent developers coming to maintain your code will
  // write letters to your parents complaining about you, so for the sake of your familial
  // reputation think carefully before you decide to use this technique. ;)
  try
    var LSuffix: string           := PSuffix.ToString;
    var TheShape: TEsShape        := TEsShape(MainForm.FindComponent('shp' + LSuffix));
    var TheLabel: TLabel          := TLabel(MainForm.FindComponent('lb' + LSuffix));
    var TheImg: TEsNinePatchImage :=  TEsNinePatchImage(MainForm.FindComponent('img' + LSuffix));

    if PSuffix = FCurrentTab then // if the button is for the currently selected tab, then simply highlight it
        begin
          TheLabel.Font.Color       := clWhite;
          TheShape.Brush.StartColor := cStartColorHighlight;
          TheShape.Brush.EndColor   := cEndColorHighlight;
          TheImg.Opacity            := 255;
        end
    else
      if OffOn = IsOn then
        begin
          TheLabel.Font.Color       := clGray;
          TheShape.Brush.StartColor := cStartColorOn;
          TheShape.Brush.EndColor   := cEndColorOn;
          TheImg.Opacity            := 125;
        end
      else
        begin
          TheLabel.Font.Color       := clGray;
          TheShape.Brush.StartColor := cStartColorOff;
          TheShape.Brush.EndColor   := cEndColorOff;
          TheImg.Opacity            := 125;
        end;
  except
    on E: Exception do
      ShowMessage('One or more of your controls is named incorrectly' + sLineBreak + '"' + E.Message + '"');
  end;
end;

procedure TMainForm.FormCreate(Sender: TObject);
begin
  FCurrentTab := 0;
  SetupCharts;
  UpdateActiveTab;
end;

procedure TMainForm.GetStatsChart(PImage: TImage; PGraphType: TGraphType);
begin
  // Create a an image in memory (for demonstration; you can load from a file instead)
  var LVisuals := TGraphVisualsSet.Create;
  try
    var LGraphData := TChartDataProvider.Create;
    LGraphData.GetChartVisuals(LVisuals, PGraphType);
    try
      SetChartVisuals(LVisuals, PGraphType);
      case PGraphType of
        chartBestSeller:
          begin
            var FBData: TGraphSeries := TGraphSeries.Create;
            try
              LGraphData.GetLineChartData(FBData);
              GraphProducer.GetBestSellerGraph(PImage.Width, PImage.Height, PImage.Picture.Bitmap, LVisuals, FBData);
            finally
              FreeAndNil(FBData);
            end;
          end;
        chartPeopleChart:
            GraphProducer.GetPeopleChart(PImage.Width, PImage.Height, PImage.Picture.Bitmap, LVisuals);
      else
        raise Exception.Create('Uknown chart type passed to GetStatsChart');
      end;
    finally
      FreeAndNil(LGraphData);
    end;
  finally
    FreeAndNil(LVisuals);
  end;
end;

procedure TMainForm.MClickExecute(Sender: TObject);
begin
  //
  // Common click despatch routine for the OnClick actions - in the demo it just shows the name of the label which was clicked.
  // In production code you would perform certain actions based on  what label was clicked.
  // For example you could have a type defined to hold the actions, and hen you can resolve the actions like so:
  //
  // type TProcArray = array of TProc;
  // var
  //   ProcArray: TProcArray;
  //
  //        ProcArray[0] := procedure
  //                        begin
  //                          ShowMessage('Anonymous Procedure 1 executed.');
  //                        end;
  //        ProcArray[1] := procedure
  //                        begin
  //                          ShowMessage('Anonymous Procedure 2 executed.');
  //                        end;
  //
  // and call it like so: ProcArray[TControl(Sender).Tag];
  //
  //
  // You can do similar things with methods:
  //
  //
  //  type
  //    TMyProcedure = procedure of object; // Method pointer type
  //    TProcedureArray = array[0..2] of TMyProcedure; // Determinate/fixed array of method pointers
  //
  //
  //  var
  //    ProcArray: TProcedureArray;
  //  begin
  //    ProcArray[0] := Self.Procedure1; // Assign procedures to the array
  //    ProcArray[1] := Self.AnotherProcedure;
  //
  // Now you can all it later like so: ProcArray[1]; // (Actually executes Self.AnotherProcedure)
  //
  // In our example you would do it like so: ProcArray[TControl(Sender).Tag];
  //
  // There are MANY other (and much better) ways of doing similar things to this - for example using a list of controls/methods,
  // or creating a custom TPanel+button+rect+label control and then assigning a method pointer as a propert0f that custom control,
  // or use object lists, generics, etc. That's the whole strength of Delphi, you can make it as flexible as you like and there's
  // more than one way to do what we want.
  //
  try
    if TControl(Sender).Tag < 12 then
      FCurrentTab := TControl(Sender).Tag;

    UpdateActiveTab;
    ShowMessageUser(TLabel(MainForm.FindComponent('lb' + TControl(Sender).Tag.ToString)).Caption + ' clicked');
  except
    on E: Exception do
      ShowMessage('One or more of your controls is named incorrectly' + sLineBreak + '"' + E.Message + '"');
  end;
end;

procedure TMainForm.MEnterExecute(Sender: TObject);
begin
  ApplyEffect(TControl(Sender).Tag, IsOn);
end;

procedure TMainForm.MLeaveExecute(Sender: TObject);
begin
  ApplyEffect(TControl(Sender).Tag, IsOff);
end;

procedure TMainForm.SetChartVisuals(PVisualSet: TGraphVisualsSet; PGraphType: TGraphType);
begin
  if PGraphType = chartBestSeller then
  begin
    BSDot1.Brush.Color := PVisualSet.Visuals[0].Color;
    BSLabel1.Caption := PVisualSet.Visuals[0].Title;
    BSDot2.Brush.Color := PVisualSet.Visuals[1].Color;
    BSLabel2.Caption := PVisualSet.Visuals[1].Title;
    BSDot3.Brush.Color := PVisualSet.Visuals[2].Color;
    BSLabel3.Caption := PVisualSet.Visuals[2].Title;
  end
  else
    begin
      CADot1.Brush.Color := PVisualSet.Visuals[0].Color;
      CALabel1.Caption := PVisualSet.Visuals[0].Title;
      CADot2.Brush.Color := PVisualSet.Visuals[1].Color;
      CALabel2.Caption := PVisualSet.Visuals[1].Title;
      {
      PVisualSet.ActivePercentage := 70;
      PVisualSet.Avg := 7;
      PVisualSet.Total := 10;
      PVisualSet.ActivePercetageString := '70%';
      }
    end;
end;

procedure TMainForm.SetupCharts;
begin
  GetStatsChart(BestsellingProductImage, chartBestSeller);
  GetStatsChart(ClientAnalysisImage, chartPeopleChart);
end;

procedure TMainForm.UpdateActiveTab;
begin
  for var iCtrl := 0 to 11 do
    ApplyEffect(iCtrl, IsOff);
end;

procedure TMainForm.WMSysCommand(var Msg: TWMSysCommand);
begin
  // This is a hack for the benefits of aesthetics. We want to show a maximize button (so we can support Windows 11 window tiling),
  // but we don't actually want the app to maximize. We can put in constraints too but for this demo, this is sufficient.
  // You shouldn't do this in production code unless you want your users to curse your bloodline and burn wicker effigies of
  // you in the middle of the town square.
  if Msg.CmdType = SC_MAXIMIZE then exit;
  inherited;
end;

end.
