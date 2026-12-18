unit SideSwitch4;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.Menus, Vcl.ExtCtrls, Vcl.StdCtrls;

type
  TfrmExList = class(TForm)
    lblDisplay: TLabel;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
  end;

var
  frmExList: TfrmExList;

implementation

{$R *.dfm}

{ TfrmExList }

procedure TfrmExList.CreateParams(var Params: TCreateParams);
begin
  inherited;
  Params.WndParent:=GetDesktopWindow;
  Params.ExStyle:=Params.ExStyle or WS_EX_NOACTIVATE;
end;

end.
