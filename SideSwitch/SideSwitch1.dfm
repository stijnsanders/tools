object frmSideSwitchMain: TfrmSideSwitchMain
  Left = 268
  Top = 15
  BorderStyle = bsNone
  Caption = 'SideSwitch'
  ClientHeight = 200
  ClientWidth = 200
  Color = clFuchsia
  TransparentColor = True
  TransparentColorValue = clFuchsia
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -13
  Font.Name = 'Verdana'
  Font.Style = []
  FormStyle = fsStayOnTop
  PopupMenu = PopupMenu1
  Position = poScreenCenter
  OnMouseDown = FormMouseDown
  OnMouseMove = FormMouseMove
  TextHeight = 16
  object tiDisplay: TTimer
    Interval = 100
    OnTimer = tiDisplayTimer
    Left = 24
    Top = 8
  end
  object PopupMenu1: TPopupMenu
    OnPopup = PopupMenu1Popup
    Left = 24
    Top = 56
    object Settings1: TMenuItem
      Caption = '&Settings...'
      OnClick = Settings1Click
    end
    object NewBlack1: TMenuItem
      Caption = 'New "Black"'
      OnClick = NewBlack1Click
    end
    object N1: TMenuItem
      Caption = '-'
    end
    object Exit1: TMenuItem
      Caption = 'E&xit'
      OnClick = Exit1Click
    end
  end
  object pmExGroup: TPopupMenu
    OnPopup = pmExGroupPopup
    Left = 24
    Top = 104
    object Removewindowfromgroup1: TMenuItem
      Caption = 'Remove &window from group'
      OnClick = Removewindowfromgroup1Click
    end
    object Updategroupwindowposition1: TMenuItem
      Caption = '&Update group window position'
      OnClick = Updategroupwindowposition1Click
    end
    object Removegroup1: TMenuItem
      Caption = '&Remove group'
      OnClick = Removegroup1Click
    end
  end
  object tiExGroup: TTimer
    Enabled = False
    Interval = 250
    OnTimer = tiExGroupTimer
    Left = 24
    Top = 152
  end
end
