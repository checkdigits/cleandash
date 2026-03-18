program cleandash;

uses
  Vcl.Forms,
  forms.mainform in 'forms.mainform.pas' {MainForm},
  Vcl.Themes,
  Vcl.Styles,
  modules.graphtypes in 'modules.graphtypes.pas',
  modules.graphproducer in 'modules.graphproducer.pas',
  modules.linegraph in 'modules.linegraph.pas',
  modules.clientanalysis in 'modules.clientanalysis.pas',
  modules.graphdataprovider in 'modules.graphdataprovider.pas';

{$R *.res}

begin
{$IFDEF DEBUG}
//  ReportMemoryLeaksOnShutdown := True;
{$ENDIF}
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  TStyleManager.TrySetStyle('Carbon');
  Application.CreateForm(TMainForm, MainForm);
  Application.Run;
end.
