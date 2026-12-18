program SideSwitch;

uses
  Forms,
  SideSwitch1 in 'SideSwitch1.pas' {frmSideSwitchMain},
  SideSwitch2 in 'SideSwitch2.pas' {frmSettings},
  SideSwitch3 in 'SideSwitch3.pas' {frmBlack},
  SideSwitch4 in 'SideSwitch4.pas' {frmExList},
  Shell32_TLB in 'Shell32_TLB.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TfrmSideSwitchMain, frmSideSwitchMain);
  Application.CreateForm(TfrmExList, frmExList);
  Application.Run;
end.
