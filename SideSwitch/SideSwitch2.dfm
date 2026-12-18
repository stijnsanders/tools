object frmSettings: TfrmSettings
  Left = 346
  Top = 111
  BorderStyle = bsDialog
  Caption = 'SideSwitch settings'
  ClientHeight = 498
  ClientWidth = 329
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -13
  Font.Name = 'Verdana'
  Font.Style = []
  Position = poScreenCenter
  TextHeight = 16
  object btnOK: TButton
    Left = 132
    Top = 463
    Width = 89
    Height = 25
    Caption = 'OK'
    Default = True
    ModalResult = 1
    TabOrder = 0
  end
  object btnCancel: TButton
    Left = 228
    Top = 463
    Width = 89
    Height = 25
    Cancel = True
    Caption = 'Cancel'
    ModalResult = 2
    TabOrder = 1
  end
  object PageControl1: TPageControl
    Left = 8
    Top = 8
    Width = 313
    Height = 449
    ActivePage = tsConf
    TabOrder = 2
    object tsConf: TTabSheet
      Caption = 'Configuration'
      object lblIconHeight: TLabel
        Left = 8
        Top = 56
        Width = 75
        Height = 16
        Caption = 'Icon height'
        FocusControl = txtIconHeight
      end
      object lblIconTimeout: TLabel
        Left = 144
        Top = 8
        Width = 119
        Height = 16
        Caption = 'Icon timeout (ms)'
        FocusControl = txtIconTimeout
      end
      object lblKeepShowing: TLabel
        Left = 8
        Top = 8
        Width = 125
        Height = 16
        Caption = 'Keep showing (ms)'
        FocusControl = txtKeepShowing
      end
      object gbActivate: TGroupBox
        Left = 8
        Top = 104
        Width = 129
        Height = 89
        Caption = 'Activate'
        TabOrder = 0
        object gbScreen: TGroupBox
          Left = 16
          Top = 16
          Width = 33
          Height = 41
          TabOrder = 0
        end
        object cbScreenTop: TCheckBox
          Left = 24
          Top = 16
          Width = 17
          Height = 17
          Checked = True
          State = cbChecked
          TabOrder = 1
        end
        object cbScreenLeft: TCheckBox
          Left = 8
          Top = 32
          Width = 17
          Height = 17
          Checked = True
          State = cbChecked
          TabOrder = 2
        end
        object cbScreenBottom: TCheckBox
          Left = 24
          Top = 48
          Width = 17
          Height = 17
          Checked = True
          State = cbChecked
          TabOrder = 3
        end
        object cbScreenRight: TCheckBox
          Left = 40
          Top = 32
          Width = 17
          Height = 17
          Checked = True
          State = cbChecked
          TabOrder = 4
        end
        object cbActivateHoldCtrl: TCheckBox
          Left = 8
          Top = 64
          Width = 113
          Height = 17
          Caption = 'by holding Ctrl'
          TabOrder = 5
        end
      end
      object btnFont: TButton
        Left = 96
        Top = 72
        Width = 73
        Height = 25
        Caption = 'Font...'
        TabOrder = 1
        OnClick = btnFontClick
      end
      object cbClock: TCheckBox
        Left = 144
        Top = 104
        Width = 97
        Height = 17
        Caption = 'Show Clock'
        TabOrder = 2
      end
      object cbSessionBoot: TCheckBox
        Left = 8
        Top = 368
        Width = 257
        Height = 17
        Caption = 'Start when Windows starts'
        TabOrder = 3
      end
      object cbSpotlight: TCheckBox
        Left = 144
        Top = 144
        Width = 121
        Height = 17
        Caption = 'Spotlight (px)'
        Checked = True
        State = cbChecked
        TabOrder = 4
      end
      object cbSwitchMirrored: TCheckBox
        Left = 8
        Top = 352
        Width = 257
        Height = 17
        Caption = 'Switch mirrored'
        TabOrder = 5
      end
      object cbTaskBarNixTopMost: TCheckBox
        Left = 8
        Top = 384
        Width = 257
        Height = 17
        Caption = 'Disable taskbar stay on top (Win7)'
        TabOrder = 6
      end
      object panClrMain: TPanel
        Left = 8
        Top = 208
        Width = 41
        Height = 41
        BevelOuter = bvLowered
        TabOrder = 7
        OnClick = btnClrMainClick
        object btnClrMain: TButton
          Left = 8
          Top = 16
          Width = 25
          Height = 17
          TabOrder = 0
          OnClick = btnClrMainClick
        end
      end
      object panClrMinimized: TPanel
        Left = 8
        Top = 304
        Width = 41
        Height = 41
        BevelOuter = bvLowered
        TabOrder = 8
        OnClick = btnClrMinimizedClick
        object btnClrMinimized: TButton
          Left = 8
          Top = 16
          Width = 25
          Height = 17
          TabOrder = 0
          OnClick = btnClrMinimizedClick
        end
      end
      object panClrVisible: TPanel
        Left = 8
        Top = 256
        Width = 41
        Height = 41
        BevelOuter = bvLowered
        TabOrder = 9
        OnClick = btnClrVisibleClick
        object btnClrVisible: TButton
          Left = 8
          Top = 16
          Width = 25
          Height = 17
          TabOrder = 0
          OnClick = btnClrVisibleClick
        end
      end
      object rgMinimized: TRadioGroup
        Left = 56
        Top = 264
        Width = 225
        Height = 81
        Caption = 'List minimized windows'
        ItemIndex = 2
        Items.Strings = (
          'on its monitor'
          'on all monitors'
          'on all + switch on restore')
        TabOrder = 10
      end
      object rgVisible: TRadioGroup
        Left = 56
        Top = 200
        Width = 225
        Height = 57
        Caption = 'List visible windows'
        ItemIndex = 0
        Items.Strings = (
          'on its monitor'
          'on all monitors')
        TabOrder = 11
      end
      object txtClock: TEdit
        Left = 144
        Top = 120
        Width = 137
        Height = 24
        TabOrder = 12
        Text = 'ccccc d/m hh:nn'
      end
      object txtIconHeight: TEdit
        Left = 8
        Top = 72
        Width = 57
        Height = 24
        TabOrder = 13
        Text = '16'
      end
      object txtIconTimeout: TEdit
        Left = 144
        Top = 24
        Width = 57
        Height = 24
        TabOrder = 14
        Text = '150'
      end
      object txtKeepShowing: TEdit
        Left = 8
        Top = 24
        Width = 57
        Height = 24
        TabOrder = 15
        Text = '1000'
      end
      object txtSpotlight: TEdit
        Left = 144
        Top = 160
        Width = 57
        Height = 24
        TabOrder = 16
        Text = '120'
      end
      object udIconHeight: TUpDown
        Left = 65
        Top = 72
        Width = 16
        Height = 24
        Associate = txtIconHeight
        Min = 8
        Max = 250
        Position = 16
        TabOrder = 17
      end
      object udIconTimeout: TUpDown
        Left = 201
        Top = 24
        Width = 16
        Height = 24
        Associate = txtIconTimeout
        Min = 1
        Max = 30000
        Position = 150
        TabOrder = 18
      end
      object udKeepShowing: TUpDown
        Left = 65
        Top = 24
        Width = 16
        Height = 24
        Associate = txtKeepShowing
        Min = 100
        Max = 10000
        Increment = 50
        Position = 1000
        TabOrder = 19
        Thousands = False
      end
      object udSpotlight: TUpDown
        Left = 201
        Top = 160
        Width = 16
        Height = 24
        Associate = txtSpotlight
        Min = 10
        Max = 10000
        Increment = 10
        Position = 120
        TabOrder = 20
        Thousands = False
      end
    end
    object tsExGrouping: TTabSheet
      Caption = 'Explorer Windows Grouping'
      ImageIndex = 1
      object lblExGroupPrefixes: TLabel
        Left = 8
        Top = 101
        Width = 195
        Height = 16
        Caption = 'Group prefixes (default '#39'%d:'#39')'
        FocusControl = txtExGroupPrefixes
      end
      object panClrExGroup: TPanel
        Left = 8
        Top = 31
        Width = 41
        Height = 41
        BevelOuter = bvLowered
        TabOrder = 1
        OnClick = btnClrMainClick
        object btnClrExGroup: TButton
          Left = 8
          Top = 16
          Width = 25
          Height = 17
          TabOrder = 0
          OnClick = btnClrExGroupClick
        end
      end
      object cbExGroupShellPaths: TCheckBox
        Left = 8
        Top = 78
        Width = 145
        Height = 17
        Caption = 'Use Shell Paths'
        Checked = True
        State = cbChecked
        TabOrder = 2
      end
      object cbExGrouping: TCheckBox
        Left = 8
        Top = 8
        Width = 286
        Height = 17
        Caption = 'Enable Explorer Windows Grouping'
        TabOrder = 0
      end
      object txtExGroupPrefixes: TMemo
        Left = 8
        Top = 123
        Width = 286
        Height = 286
        ScrollBars = ssVertical
        TabOrder = 3
        WantTabs = True
        WordWrap = False
      end
    end
  end
  object FontDialog1: TFontDialog
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'Tahoma'
    Font.Style = []
    Left = 256
    Top = 296
  end
  object ColorDialog1: TColorDialog
    Left = 256
    Top = 344
  end
end
