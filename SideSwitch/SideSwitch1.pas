unit SideSwitch1;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls, Menus;

const
  WM_DetectSwitch = WM_USER+1;

type
  TfrmSideSwitchMain = class(TForm)
    tiDisplay: TTimer;
    PopupMenu1: TPopupMenu;
    Exit1: TMenuItem;
    Settings1: TMenuItem;
    N1: TMenuItem;
    NewBlack1: TMenuItem;
    pmExGroup: TPopupMenu;
    Removewindowfromgroup1: TMenuItem;
    Removegroup1: TMenuItem;
    tiExGroup: TTimer;
    Updategroupwindowposition1: TMenuItem;
    procedure tiDisplayTimer(Sender: TObject);
    procedure btnSwitchClick(Sender: TObject);
    procedure FormMouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure FormMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure btnClearClick(Sender: TObject);
    procedure Exit1Click(Sender: TObject);
    procedure Settings1Click(Sender: TObject);
    procedure btnHideClick(Sender: TObject);
    procedure PopupMenu1Popup(Sender: TObject);
    procedure NewBlack1Click(Sender: TObject);
    procedure lblListClick(Sender: TObject);
    procedure Removewindowfromgroup1Click(Sender: TObject);
    procedure Removegroup1Click(Sender: TObject);
    procedure pmExGroupPopup(Sender: TObject);
    procedure lblDisplayClick(Sender: TObject);
    procedure lblDisplayMouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure tiExGroupTimer(Sender: TObject);
    procedure Updategroupwindowposition1Click(Sender: TObject);
  private
    FMutex:THandle;
    FHideTC:cardinal;
    FTargetMon:TMonitor;
    FAppList:array of record
      h:THandle;
      y:integer;
    end;
    FRender1,FRender2:TBitmap;
    FCanvas:TCanvas;
    FAppListCount,FCanvasWidth,FCanvasHeight,FListY,FCCounter:integer;
    FActivateTop,FActivateLeft,FActivateBottom,FActivateRight,FActivateHoldCtrl,
    FIsListing,FListUpsideDown,FSwitchMirrored,FSpotlight,
    FTaskBarNixTopMost,FShowClock,FShowTestButton,FShowAll,FShowFullInfo,
    FExGroup,FExGroupShellPaths,FDrawNext,FAppMini,FFirstShow:boolean;
    FClockDTF:string;
    FListSkip,FTaskBarHIcon,FAppHandle1,FAppHandle2:THandle;
    FKeepShowingMS,FIconTimeoutMS:cardinal;
    FBorderMargin,FIconHeight,FShowVisible,FShowMinimized,FSpotlightPx:integer;
    FColorMain,FColorVisible,FColorMinimized,FExGroupColor:TColor;
    FDesktopRect,FMonitorRect:TRect;
    FBlackForms:array of TForm;

    //Explorer Windows Grouping
    FGroups:array of record
      wp:TWindowPlacement;
    end;
    FGroupsSize,FGroupsIndex:integer;
    FHandles:array of record
      h:THandle;
      g:integer;
      p:string;
      t:integer;
    end;
    FHandlesSize,FHandlesIndex,FHandlesTouched:integer;
    FLabels:array of record
      val:integer;
      lbl:TLabel;
    end;
    FExGroupPrefixes:TStringList;
    FLabelsSize,FLabelsIndex:integer;
    FHookSwitch,FHookMoveSize,FHookClose:THandle;
    FHotHandle:THandle;
    FHotGroup,FHotWidth,FDropTimeout,FDropGroup:integer;
    FHotDropped,FDropAuto:boolean;

    function WindowOnMonitor(h:THandle):boolean;
    function ListWindow(h: HWND): boolean;
    function ClearWindow(h: HWND): boolean;
    function TestWindow(h: HWND): boolean;
    procedure SwitchWindow(h: THandle);
    procedure TestListWindows;
    procedure BlackClose(Sender: TObject);

    procedure DetectSwitch(hwnd:THandle);
    procedure DetectClose(hwnd:THandle);
    function GroupName(gi:integer;h1:THandle):string;
    procedure SetLabel(li,Value:integer;const Display:string);
    function LookupHandle(h:THandle):integer;
    procedure UpdateLastKnownPaths;
    procedure DropDown;
    procedure ResetDropDown(AllowAutoDrop:boolean);
    procedure ExGroupInitialize;
    procedure CheckExGroup(h: HWND; var x: integer);
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure DoCreate; override;
    procedure DoDestroy; override;
    procedure DoShow; override;
    procedure WMDisplayChange(var Msg: TWMDisplayChange); message WM_DISPLAYCHANGE;
    procedure WMDetectSwitch(var Msg: TMessage); message WM_DetectSwitch;
  end;

var
  frmSideSwitchMain: TfrmSideSwitchMain;

function InternalGetWindowText(hWnd: HWND; lpString: PWideChar; nMaxCount: Integer): Integer; stdcall;
function GetShellWindow: HWND; stdcall;

implementation

uses Types, SideSwitch2, Registry, SideSwitch3, SideSwitch4, ActiveX,
  Shell32_TLB;

{$R *.dfm}

{$WARN SYMBOL_PLATFORM OFF}

var
  xShell: Shell;

{ TfrmSideSwitchMain }

const
  ShowItsMonitor=0;
  ShowAllMonitors=1;
  ShowAllMonitorsSwitch=2;

  Glyph_Minimize=' _ ';
  Glyph_Restore=' + ';
  Glyph_Close=' x ';

  Default_KeepShowingMS=1000;
  Default_IconTimeoutMS=150;
  Default_BorderMargin=32;
  Default_IconHeight=16;
  Default_ColorMain=clRed;
  Default_ColorVisible=clSkyBlue;
  Default_ColorMinimized=clSilver;
  Default_ShowVisible=ShowItsMonitor;
  Default_ShowMinimized=ShowAllMonitorsSwitch;
  Default_SwitchMirrored=false;
  Default_TaskBarNixTopMost=false;
  Default_ShowClock=false;
  Default_ClockDTF=' ddd d/m hh:nn ';
  Default_Spotlight=true;
  Default_SpotlightPx=120;
  Default_ExGroupColor=$00CCFF;//see frmExList
  ICON_SMALL2=2;//since winXP

  DisplaySlotY=20;
  DisplayHeight=18;
  DisplayMarginY=2;
  DisplayWidthMaximized=400;
  AutoRollUpTimerCount=6;//see also Timer1.Interval

function InternalGetWindowText; external user32 name 'InternalGetWindowText';
function GetShellWindow; external user32 name 'GetShellWindow';

function DoListWindow(h:HWND; l:LongInt):Boolean; stdcall;
begin
  Result:=frmSideSwitchMain.ListWindow(h);
end;

function DoClearWindow(h:HWND; l:LongInt):Boolean; stdcall;
begin
  Result:=frmSideSwitchMain.ClearWindow(h);
end;

function DoTestWindow(h:HWND; l:LongInt):Boolean; stdcall;
begin
  Result:=frmSideSwitchMain.TestWindow(h);
end;

procedure TfrmSideSwitchMain.tiDisplayTimer(Sender: TObject);
var
  i,h,mw4,mh4:integer;
  m:TMonitor;
  r:TRect;
  p:TPoint;
  q:HRGN;
  s:string;
  ts:TSize;
  DoList:boolean;
begin
  m:=nil;//counter warning
  if Visible and (GetTickCount>FHideTC) then
   begin
    Visible:=false;
    FShowAll:=false;
   end;

  if ((GetKeyState(VK_SHIFT) and $80)=0) and
    ((GetKeyState(VK_CONTROL) and $80)<>0) then
    inc(FCCounter)
  else
    FCCounter:=0;

  if not(FIsListing) then
   begin
    FIsListing:=true;
    try
      p:=Mouse.CursorPos;
      i:=0;
      DoList:=FDrawNext;
      FListUpsideDown:=false;
      while (i<Screen.MonitorCount) and not(DoList) do
       begin
        m:=Screen.Monitors[i];
        mw4:=m.Width div 4;
        mh4:=m.Height div 4;
        if FActivateTop and (p.Y=m.Top) and
          (p.X>=m.Left+mw4) and (p.X<=m.Left+mw4*3) then //top
         begin
          r:=Rect(
            m.Left+mw4,m.Top+FBorderMargin,
            m.Left+mw4*3,m.Top+m.Height-FBorderMargin);
          DoList:=true;
         end
        else
        if FActivateBottom and (p.Y=m.Top+m.Height-1) and
          (p.X>=m.Left+mw4) and (p.X<=m.Left+mw4*3) then //bottom
         begin
          r:=Rect(
            m.Left+mw4,m.Top+FBorderMargin,
            m.Left+mw4*3,m.Top+m.Height-FBorderMargin);
          FListUpsideDown:=true;
          DoList:=true;
         end
        else
        if FActivateLeft and (p.X=m.Left) and
          (p.Y>=m.Top+mh4) and (p.Y<=m.Top+mh4*3) then //left
         begin
          r:=Rect(
            m.Left+FBorderMargin,m.Top+mh4,
            m.Left+mw4*3,m.Top+m.Height);
          DoList:=true;
         end
        else
        if FActivateRight and (p.X=m.Left+m.Width-1) and
          (p.Y>=m.Top+(m.Height div 4)) and (p.Y<=m.Top+(m.Height div 4)*3) then //right
         begin
          r:=Rect(
            m.Left+mw4*2,m.Top+mh4,
            m.Left+m.Width-FBorderMargin,m.Top+m.Height);
          DoList:=true;
         end
        else
        if FActivateHoldCtrl and (FCCounter=3) and
          (p.X>=m.Left) and (p.X<=m.Left+m.Width) and
          (p.Y>=m.Top) and (p.Y<=m.Top+m.Height) then
         begin
          if p.Y<m.Top+m.Height-mh4 then
           begin
            r:=Rect(p.X+8,p.Y+8,p.X+m.Width,p.Y+m.Height);
            DoList:=true;
           end
          else
           begin
            r:=Rect(p.X+8,p.Y-m.Height+8,p.X+m.Width,p.Y-8);
            FListUpsideDown:=true;
            DoList:=true;
           end;
         end;
        inc(i);
       end;

      if DoList then
       begin
        if FDrawNext then FDrawNext:=false else
         begin
          BoundsRect:=r;
          FTargetMon:=m;
          FMonitorRect:=m.BoundsRect;
          FDesktopRect:=Screen.DesktopRect;
          FListSkip:=GetShellWindow;//'Program Manager'
          FCanvasWidth:=r.Right-r.Left;//ClientWidth
          FCanvasHeight:=r.Bottom-r.Top;//ClientHeight
          if FSpotlight then
           begin
            FRender2.Width:=FCanvasWidth;
            FRender2.Height:=FCanvasHeight;
            //FCanvas:=FRender.Canvas;
           end
          else
            ;//FCanvas:=Canvas;
         end;
        FRender1.Width:=FCanvasWidth;
        FRender1.Height:=FCanvasHeight;
        FCanvas:=FRender1.Canvas;
        FCanvas.Brush.Style:=bsSolid;
        FCanvas.Brush.Color:=Color;
        FCanvas.FillRect(Rect(0,0,FCanvasWidth,FCanvasHeight));
        Visible:=true;
        if FListUpsideDown then FListY:=FCanvasHeight-FIconHeight-2 else FListY:=0;
        ShowWindow(Application.Handle,SW_HIDE);

        FAppListCount:=1;
        SetLength(FAppList,FAppListCount);
        FAppList[0].h:=0;
        FAppList[0].y:=FListY;
        FCanvas.Brush.Color:=FColorMain;

        i:=0;
        h:=FIconHeight*5;
        FCanvas.TextRect(Rect(i,FListY,i+h,FListY+FIconHeight),
          i+FIconHeight+(FIconHeight div 2),FListY,'Hide');
        inc(i,h+FIconHeight);
        FCanvas.TextRect(Rect(i,FListY,i+h,FListY+FIconHeight),
          i+FIconHeight+(FIconHeight div 2),FListY,'Clear');
        inc(i,h+FIconHeight);
        if Screen.MonitorFromWindow(GetForegroundWindow,mdNull)<>FTargetmon then
          FCanvas.TextRect(Rect(i,FListY,i+h,FListY+FIconHeight),
            i+FIconHeight+(FIconHeight div 2),FListY,'Switch');

        inc(i,h+FIconHeight);
        FCanvas.TextRect(Rect(i,FListY,i+h,FListY+FIconHeight),
          i+FIconHeight+(FIconHeight div 2),FListY,'More');

        if FShowTestButton then
         begin
          inc(i,h+FIconHeight);
          FCanvas.TextRect(Rect(i,FListY,i+h,FListY+FIconHeight),
            i+FIconHeight+(FIconHeight div 2),FListY,'Test');
         end;

        if FShowClock then
         begin
          s:=FormatDateTime(FClockDTF,Now);
          ts:=FCanvas.TextExtent(s);
          if ts.cx<h then ts.cx:=h-8;
          inc(i,h+FIconHeight);
          FCanvas.TextRect(Rect(i,FListY,i+ts.cx+8,FListY+FIconHeight),
            i+4,FListY,s);
         end;

        if FListUpsideDown then dec(FListY,FIconHeight+2) else inc(FListY,FIconHeight+2);

        FAppHandle1:=0;
        FAppHandle2:=0;
        FAppMini:=false;
        //FShowAll:=(GetKeyState(VK_CONTROL) and $80)<>0;//Replaced by "more" button
        FShowFullInfo:=(GetKeyState(VK_SHIFT) and $80)<>0;
        EnumWindows(@DoListWindow,0);

        FHideTC:=GetTickCount+FKeepShowingMS;
       end;

      if Visible then
        if FSpotlight then
         begin
          FRender2.Canvas.Brush.Style:=bsSolid;
          FRender2.Canvas.Brush.Color:=Color;
          FRender2.Canvas.FillRect(Rect(0,0,FCanvasWidth,FCanvasHeight));
          p:=ScreenToClient(p);
          q:=CreateEllipticRgn(p.X-FSpotlightPx,p.Y-FSpotlightPx,
            p.X+FSpotlightPx,p.Y+FSpotlightPx);
          SelectClipRgn(FRender2.Canvas.Handle,q);
          BitBlt(FRender2.Canvas.Handle,0,0,FCanvasWidth,FCanvasHeight,FCanvas.Handle,0,0,SRCCOPY);
          SelectClipRgn(FRender2.Canvas.Handle,0);
          DeleteObject(q);
          BitBlt(Canvas.Handle,0,0,FCanvasWidth,FCanvasHeight,FRender2.Canvas.Handle,0,0,SRCCOPY);
         end
        else
         begin
          BitBlt(Canvas.Handle,0,0,FCanvasWidth,FCanvasHeight,FCanvas.Handle,0,0,SRCCOPY);
         end;

    except
      //silent (e.g. when workstation is locked)
    end;
    FIsListing:=false;
   end;
end;

function TfrmSideSwitchMain.WindowOnMonitor(h:THandle):boolean;
var
  p:TWindowPlacement;
  r:TRect;
  i,j:integer;
begin
  //Result:=Screen.MonitorFromWindow(h,mdNull)=m;
  Result:=GetWindowPlacement(h,@p);
  if Result then
   begin
    r:=p.rcNormalPosition;
    //Delphi apps use Application.Handle window of 0x0 pixels
    if r.Top=r.Bottom then
     begin
      Result:=GetWindowPlacement(GetLastActivePopup(h),@p);
      if Result then r:=p.rcNormalPosition;
     end;
   end;
  if Result then
   begin
    if FDesktopRect.Left>r.Left then r.Left:=FDesktopRect.Left;
    if FDesktopRect.Right<r.Right then r.Right:=FDesktopRect.Right;
    if r.Top=r.Bottom then
     begin
      if FDesktopRect.Top>r.Top then r.Top:=FDesktopRect.Top;
      if FDesktopRect.Bottom<r.Top then r.Bottom:=FDesktopRect.Top;
      r.Bottom:=r.Top;
     end
    else
     begin
      if FDesktopRect.Top>r.Top then r.Top:=FDesktopRect.Top;
      if FDesktopRect.Bottom<r.Bottom then r.Bottom:=FDesktopRect.Bottom;
     end;
    if (r.Left<=r.Right) and (r.Top<=r.Bottom) then
     begin
      if r.Top=r.Bottom then inc(r.Bottom); 
      i:=(r.Right-r.Left)*(r.Bottom-r.Top);
      if FMonitorRect.Left>r.Left then r.Left:=FMonitorRect.Left;
      if FMonitorRect.Right<r.Right then r.Right:=FMonitorRect.Right;
      if r.Top=r.Bottom then
       begin
        if FMonitorRect.Top>r.Top then r.Top:=FMonitorRect.Top;
        if FMonitorRect.Bottom<r.Top then r.Top:=FMonitorRect.Bottom;
        r.Bottom:=r.Top;
       end
      else
       begin
        if FMonitorRect.Top>r.Top then r.Top:=FMonitorRect.Top;
        if FMonitorRect.Bottom<r.Bottom then r.Bottom:=FMonitorRect.Bottom;
       end;
      if (r.Left<=r.Right) and (r.Top<=r.Bottom) then j:=(r.Right-r.Left)*(r.Bottom-r.Top) else j:=-1;
      Result:=j*4>=i;
     end
    else
      Result:=false;
   end;
end;

procedure TfrmSideSwitchMain.CheckExGroup(h:HWND;var x:integer);
var
  i,g,n:integer;
  ts:TSize;
  s:string;
begin
  i:=0;
  while (i<FHandlesIndex) and (FHandles[i].h<>h) do inc(i);
  if i<FHandlesIndex then
   begin

    g:=FHandles[i].g;
    n:=1;
    i:=0;
    while (i<FHandlesIndex) and (FHandles[i].h<>h) do
     begin
      if FHandles[i].g=g then inc(n);
      inc(i);
     end;

    if g<FExGroupPrefixes.Count then
      s:=Format('%s%d',[FExGroupPrefixes[g],n])
    else
      s:=Format('%d:%d',[g+1,n]);
    ts:=FCanvas.TextExtent(s);
    FCanvas.Brush.Color:=FExGroupColor;
    FCanvas.TextRect(Rect(
      FIconHeight+x-2,FListY,
      FIconHeight+x+ts.cx+8,FListY+FIconHeight),
      FIconHeight+x+4,FListY,s);

    inc(x,ts.cx);
    inc(x,10);
   end;
end;

function TfrmSideSwitchMain.ListWindow(h:HWND):boolean;
var
  hp,hx:THandle;
  s:WideString;
  b,l,IsBlack:boolean;
  x,x1,i:integer;
  wp:TWindowPlacement;
  BlackColor:TColor;
begin
  if (h<>Handle) and (h<>FListSkip) and IsWindowVisible(h) then
   begin
    IsBlack:=false;//default
    BlackColor:=clBlack;//default
    hp:=GetWindowLong(h,GWL_HWNDPARENT);
    if hp=0 then //see TfrmBlack.CreateParams
     begin
      i:=0;
      while (i<Length(FBlackForms)) and
        not((FBlackForms[i]<>nil) and (FBlackForms[i].Handle=h)) do inc(i);
      if i<Length(FBlackForms) then
       begin
        IsBlack:=true;
        BlackColor:=FBlackForms[i].Color;
       end;
     end;

    if IsBlack or (hp=0) or (GetWindow(h,GW_OWNER)=0) or (FShowAll and (
      ((GetWindowLong(h,GWL_EXSTYLE) and WS_EX_APPWINDOW)<>0) or
      ((GetWindowLong(hp,GWL_EXSTYLE) and WS_EX_APPWINDOW)<>0))) then
     begin
      b:=IsIconic(h);
      if FShowFullInfo then l:=true else
        if b then
          l:=(FShowMinimized<>ShowItsMonitor) or WindowOnMonitor(h)
        else
          l:=(FShowVisible<>ShowItsMonitor) or WindowOnMonitor(h);
      if l and not(FShowAll)
        and (GetWindow(h,GW_CHILD)=0) and GetWindowPlacement(h,@wp) then
        if h=FAppHandle1 then
         begin
          h:=FAppHandle2;
          b:=FAppMini;
          FAppHandle1:=0;
          FAppHandle2:=0;
          FAppMini:=false;
         end
        else
          l:=not((wp.flags=0)
            and (wp.rcNormalPosition.Top=wp.rcNormalPosition.Bottom)
            and (wp.rcNormalPosition.Left=wp.rcNormalPosition.Right));
      if l then
       begin
        x:=Font.Size*7 div 3;
        FCanvas.Brush.Color:=FColorMain;
        if b then
          FCanvas.TextOut(0,FListY,Glyph_Restore)
        else
          FCanvas.TextOut(0,FListY,Glyph_Minimize);
        FCanvas.TextOut(x,FListY,Glyph_Close);
        inc(x,x);
        SetLength(s,1024);

        if IsBlack and not(FShowAll and FShowFullInfo) then
         begin
          //

          i:=FListY+FIconHeight div 2;
          FCanvas.Brush.Color:=BlackColor;
          FCanvas.FillRect(Rect(x+8,FListY+1,x+10+FIconHeight*20,FListY+FIconHeight-3));
          FCanvas.Brush.Color:=clRed;
          FCanvas.FillRect(Rect(x+2,FListY-1,x+4,FListY+FIconHeight+1));
          FCanvas.FillRect(Rect(x+6,i-3,x+6+FIconHeight*20,i-1));

         end
        else
         begin

          if FShowAll and FShowFullInfo then
           begin
            SetLength(s,GetClassNameW(h,PWideChar(s),1023));
            if GetWindowPlacement(h,@wp) then
              s:=s+Format(' %.8x %d,%d %d,%d',[
                wp.flags,
                wp.rcNormalPosition.Left,
                wp.rcNormalPosition.Top,
                wp.rcNormalPosition.Right-wp.rcNormalPosition.Left,
                wp.rcNormalPosition.Bottom-wp.rcNormalPosition.Top
              ]);
           end
          else
            SetLength(s,InternalGetWindowText(h,PWideChar(s),1023));

          FCanvas.Brush.Color:=clRed;
          FCanvas.FillRect(Rect(x+2,FListY-1,x+4,FListY+FIconHeight+1));

          x1:=x;

          if FExGroup then CheckExGroup(h,x);
          inc(x,FIconHeight);

          if b then
            FCanvas.Brush.Color:=FColorMinimized
          else
            FCanvas.Brush.Color:=FColorVisible;
          FCanvas.TextRect(Rect(
            x-2,FListY,
            x+10+FCanvas.TextWidth(s),FListY+FIconHeight),
            x+4,FListY,s);

          x:=x1;
          hx:=0;//default
          if FIconHeight<=24 then
           begin
            if hx=0 then if SendMessageTimeout(h,WM_GETICON,ICON_SMALL2,0,SMTO_ABORTIFHUNG,FIconTimeoutMS,PDWORD_PTR(@hx))=0 then hx:=0;
            if hx=0 then if SendMessageTimeout(h,WM_GETICON,ICON_SMALL,0,SMTO_ABORTIFHUNG,FIconTimeoutMS,PDWORD_PTR(@hx))=0 then hx:=0;
            if hx=0 then hx:=GetClassLong(h,GCL_HICONSM);
           end;
          if hx=0 then if SendMessageTimeout(h,WM_GETICON,ICON_BIG,0,SMTO_ABORTIFHUNG,FIconTimeoutMS,PDWORD_PTR(@hx))=0 then hx:=0;
          if hx=0 then hx:=GetClassLong(h,GCL_HICON);
          if (hx=0) and (hp<>0) then
           begin
            if FIconHeight<=24 then
             begin
              if hx=0 then if SendMessageTimeout(hp,WM_GETICON,ICON_SMALL2,0,SMTO_ABORTIFHUNG,FIconTimeoutMS,PDWORD_PTR(@hx))=0 then hx:=0;
              if hx=0 then if SendMessageTimeout(hp,WM_GETICON,ICON_SMALL,0,SMTO_ABORTIFHUNG,FIconTimeoutMS,PDWORD_PTR(@hx))=0 then hx:=0;
              if hx=0 then hx:=GetClassLong(hp,GCL_HICONSM);
             end;
            if hx=0 then if SendMessageTimeout(hp,WM_GETICON,ICON_BIG,0,SMTO_ABORTIFHUNG,FIconTimeoutMS,PDWORD_PTR(@hx))=0 then hx:=0;
            if hx=0 then hx:=GetClassLong(hp,GCL_HICON);
           end;
          if hx=0 then
           begin
            SetLength(s,1024);
            SetLength(s,GetClassNameW(h,PWideChar(s),1023));
            if s='Shell_TrayWnd' then
             begin
              hx:=FTaskBarHIcon;
              if FTaskBarNixTopMost then
               begin
                hp:=GetForegroundWindow;
                i:=GetWindowLong(h,GWL_EXSTYLE);
                if ((i and WS_EX_TOPMOST)<>0) and (h<>hp) then
                 begin
                  dec(i,WS_EX_TOPMOST);
                  SetWindowLong(h,GWL_EXSTYLE,i);
                  //SetWindowPos(h,hp,?
                  SetWindowPos(h,HWND_BOTTOM,0,0,0,0,
                    SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE or SWP_ASYNCWINDOWPOS);
                  SetWindowPos(hp,HWND_NOTOPMOST,0,0,0,0,
                    SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE or SWP_ASYNCWINDOWPOS);
                 end;
               end;
             end;
           end;
          //if hx=0 then default?
          DrawIconEx(FCanvas.Handle,x,FListY,hx,FIconHeight,FIconHeight,0,0,DI_NORMAL);
         end;

        SetLength(FAppList,FAppListCount+1);
        FAppList[FAppListCount].h:=h;
        FAppList[FAppListCount].y:=FListY;
        inc(FAppListCount);
        if FListUpsideDown then dec(FListY,FIconHeight+2) else inc(FListY,FIconHeight+2);
       end;
     end
    else
      if hp<>0 then
       begin
        FAppHandle1:=hp;
        FAppHandle2:=h;
        FAppMini:=IsIconic(h);
       end
      else
       begin
        FAppHandle1:=0;
        FAppHandle2:=0;
        FAppMini:=false;
       end;
   end;
  Result:=FListY<FCanvasHeight;
end;

procedure TfrmSideSwitchMain.btnSwitchClick(Sender: TObject);
var
  h:THandle;
begin
  h:=GetForegroundWindow;
  if h=Handle then h:=GetWindow(h,GW_HWNDNEXT);
  SwitchWindow(h);
  FHideTC:=GetTickCount+(FKeepShowingMS div 2);
end;

procedure TfrmSideSwitchMain.SwitchWindow(h:THandle);
var
  m:TMonitor;
  p:TWindowPlacement;
  r:TRect;
  r1,r2:integer;
begin
  m:=Screen.MonitorFromWindow(h);
  if m<>FTargetMon then
   begin
    p.length:=SizeOf(TWindowPlacement);
    Win32Check(GetWindowPlacement(h,@p));
    r:=p.rcNormalPosition;
    if FSwitchMirrored and ((m.MonitorNum and 1)<>(FTargetMon.MonitorNum and 1)) then
     begin
      r1:=m.Left+m.Width-r.Right;
      r2:=m.Left+m.Width-r.Left;
     end
    else
     begin
      r1:=r.Left-m.Left;
      r2:=r.Right-m.Left;
     end;
    p.rcNormalPosition.Left  :=FTargetMon.Left+r1*FTargetMon.Width  div m.Width;
    p.rcNormalPosition.Top   :=FTargetMon.Top +(r.Top -m.Top )*FTargetMon.Height div m.Height;
    p.rcNormalPosition.Right :=FTargetMon.Left+r2*FTargetMon.Width  div m.Width;
    p.rcNormalPosition.Bottom:=FTargetMon.Top +(r.Bottom-m.Top )*FTargetMon.Height div m.Height;
    Win32Check(SetWindowPlacement(h,@p));
    if IsZoomed(h) then
     begin
      Win32Check(GetWindowRect(h,r));
      Win32Check(MoveWindow(h,
        FTargetMon.Left+(r.Left-m.Left)*FTargetMon.Width  div m.Width,
        FTargetMon.Top +(r.Top -m.Top )*FTargetMon.Height div m.Height,
        (r.Right -r.Left)*FTargetMon.Width  div m.Width,
        (r.Bottom-r.Top )*FTargetMon.Height div m.Height,
        true));
     end;
   end;
end;

procedure TfrmSideSwitchMain.FormMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
begin
  FHideTC:=GetTickCount+FKeepShowingMS;
end;

procedure TfrmSideSwitchMain.FormMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  i:integer;
  h:THandle;
begin
  if Button=mbLeft then
   begin
    i:=0;
    while (i<Length(FAppList)) and not((Y>=FAppList[i].y) and (Y<FAppList[i].y+FIconHeight+2)) do inc(i);
    if (i<Length(FAppList)) then
     begin
       h:=FAppList[i].h;
      if h=0 then
        case X div (FIconHeight*6) of
          0:btnHideClick(Sender);
          1:btnClearClick(Sender);
          2:btnSwitchClick(Sender);
          3:
           begin
            FShowAll:=true;
            FDrawNext:=true;
           end;
          4:if FShowTestButton then TestListWindows
          //5:if FShowClock then open settings?
          //6:
        end
      else
        case X div (Font.Size*7 div 3) of
          0://min/restore
            if IsIconic(h) then
             begin
              ShowWindow(h,SW_RESTORE);
              if FShowMinimized=ShowAllMonitorsSwitch then SwitchWindow(h);
              FCanvas.Brush.Color:=FColorVisible;
              FCanvas.TextOut(0,FAppList[i].y,Glyph_Minimize);
             end
            else
             begin
              ShowWindow(h,SW_MINIMIZE);
              FCanvas.Brush.Color:=FColorMinimized;
              FCanvas.TextOut(0,FAppList[i].y,Glyph_Restore);
             end;
          1://close
           begin
            if (GetKeyState(VK_CONTROL) and $80)<>0 then
              PostMessage(h,WM_QUIT,0,0)
            else
              PostMessage(h,WM_CLOSE,0,0);
            FCanvas.Brush.Color:=Color;
            FCanvas.FillRect(Rect(0,FAppList[i].y,Width,FAppList[i].y+FIconHeight+1));
           end;
          else
           begin
            if IsIconic(h) then
             begin
              ShowWindow(h,SW_RESTORE);
              if (FShowMinimized=ShowAllMonitorsSwitch) or (FShowFullInfo) then
                SwitchWindow(h);
             end;
            SetForegroundWindow(h);
            if FExGroup then //and GetClassNameW(h)='CabinetWClass'?
              DetectSwitch(h);
           end;
        end;
     end;
   end;
end;

procedure TfrmSideSwitchMain.btnClearClick(Sender: TObject);
begin
  SetLength(FAppList,0);
  //FHideTC:=GetTickCount+(FKeepShowingMS div 2);
  Visible:=false;
  EnumWindows(@DoClearWindow,0);
end;

function TfrmSideSwitchMain.ClearWindow(h:HWND):boolean;
var
  hp:THandle;
  p:NativeUInt;
  wp:TWindowPlacement;
  b:boolean;
begin
  if (h<>Handle) and IsWindowVisible(h) then
   begin
    hp:=GetWindowLong(h,GWL_HWNDPARENT);
    b:=(hp=0) or (GetWindow(h,GW_OWNER)=0);
    if b then b:=not(IsIconic(h)) and WindowOnMonitor(h);
    if b then b:=(GetWindowLong(h,GWL_EXSTYLE)
      and (WS_EX_NOACTIVATE or WS_EX_TOPMOST))=0;
    if b and (GetWindow(h,GW_CHILD)=0) and GetWindowPlacement(h,@wp) then
      b:=not((wp.flags=0)
        and (wp.rcNormalPosition.Right=0)
        and (wp.rcNormalPosition.Left=0)
        and (wp.rcNormalPosition.Bottom=0)
        and (wp.rcNormalPosition.Top=0));
    if b then
     begin
      GetWindowThreadProcessId(h,@p);
      SendMessageTimeout(h,WM_SYSCOMMAND,SC_MINIMIZE,0,SMTO_ABORTIFHUNG,FIconTimeoutMS,PDWORD_PTR(@p));
     end;
   end;
  Result:=true;
end;

procedure TfrmSideSwitchMain.Exit1Click(Sender: TObject);
begin
  Close;
end;

procedure TfrmSideSwitchMain.CreateParams(var Params: TCreateParams);
begin
  inherited;
  Params.ExStyle:=Params.ExStyle or WS_EX_NOACTIVATE;
  Params.WndParent:=GetDesktopWindow;
end;

procedure TfrmSideSwitchMain.DoCreate;
var
  fs:TFontStyles;
begin
  inherited;
  FIsListing:=false;
  FMutex:=CreateMutex(nil,false,'SideSwitch_SingleInstance');
  if (FMutex=0) or (GetLastError=ERROR_ALREADY_EXISTS) then
   begin
    MessageBox(GetDesktopWindow,'An instance of SideSwitch is already running.'#13#10+
      'Move the mouse pointer to the edges of the screen to see a list of windows on that monitor.',
      'SideSwitch',MB_ICONINFORMATION or MB_OK or MB_SYSTEMMODAL);
    PostQuitMessage(1);
    Exit;
   end;
  //defaults
  FKeepShowingMS:=Default_KeepShowingMS;
  FIconTimeoutMS:=Default_IconTimeoutMS;
  FBorderMargin:=Default_BorderMargin;
  FIconHeight:=Default_IconHeight;
  FColorMain:=Default_ColorMain;
  FColorVisible:=Default_ColorVisible;
  FColorMinimized:=Default_ColorMinimized;
  FShowVisible:=Default_ShowVisible;
  FShowMinimized:=Default_ShowMinimized;
  FSwitchMirrored:=Default_SwitchMirrored;
  FTaskBarNixTopMost:=Default_TaskBarNixTopMost;
  FShowClock:=Default_ShowClock;
  FClockDTF:=Default_ClockDTF;
  FSpotlight:=Default_Spotlight;
  FSpotlightPx:=Default_SpotlightPx;
  FShowTestButton:=(ParamCount>0) and (LowerCase(ParamStr(1))='/test');
  FCCounter:=0;
  FDrawNext:=false;
  FActivateTop:=true;
  FActivateLeft:=true;
  FActivateRight:=true;
  FActivateBottom:=true;
  FExGroup:=false;
  FExGroupShellPaths:=true;
  FExGroupColor:=Default_ExGroupColor;
  FExGroupPrefixes:=TStringList.Create;
  with TRegistry.Create do
   begin
    try
      if OpenKeyReadOnly('\Software\Double Sigma Programming\SideSwitch') then
       begin
        FKeepShowingMS:=ReadInteger('KeepShowingMS');
        FBorderMargin:=ReadInteger('BorderMargin');
        FIconHeight:=ReadInteger('IconHeight');
        Self.Font.Size:=ReadInteger('FontSize');
        Self.Font.Name:=ReadString('FontName');
        fs:=[];
        if ReadBool('FontItalic') then Include(fs,fsItalic);
        if ReadBool('FontBold') then Include(fs,fsBold);
        Self.Font.Style:=fs;
        Self.Font.Color:=ReadInteger('FontColor');
        FColorMain:=ReadInteger('MainColor');
        FColorVisible:=ReadInteger('VisibleColor');
        FColorMinimized:=ReadInteger('MinimizedColor');
        FShowVisible:=ReadInteger('ShowVisible');
        FShowMinimized:=ReadInteger('ShowMinimized');
        FIconTimeoutMS:=ReadInteger('IconTimeoutMS');
        FSwitchMirrored:=ReadBool('SwitchMirrored');
        FTaskBarNixTopMost:=ReadBool('TaskBarNixTopMost');
        FActivateTop:=ReadBool('ActivateTop');
        FActivateLeft:=ReadBool('ActivateLeft');
        FActivateRight:=ReadBool('ActivateRight');
        FActivateBottom:=ReadBool('ActivateBottom');
        FActivateHoldCtrl:=ReadBool('ActivateHoldCtrl');
        FShowClock:=ReadBool('ShowClock');
        FClockDTF:=ReadString('ClockDTF');
        FSpotlight:=ReadBool('Spotlight');
        FSpotlightPx:=ReadInteger('SpotlightPx');
        FExGroup:=ReadBool('ExGrouping');
        FExGroupColor:=ReadInteger('ExGroupColor');
        FExGroupShellPaths:=ReadBool('ExGroupShellPaths');
        FExGroupPrefixes.AddStrings(ReadMultiString('ExGroupPrefixes'));
        CloseKey;
       end;
    except
      //silent, use defaults
    end;
    Free;
   end;
  FRender1:=TBitmap.Create;
  FRender1.Canvas.Brush.Color:=Color;
  FRender1.Canvas.Font.Assign(Font);
  FRender1.PixelFormat:=pf32bit;//TODO copy from screen canvas?
  FRender2:=TBitmap.Create;
  FRender2.Canvas.Brush.Color:=Color;
  FRender2.Canvas.Font.Assign(Font);
  FRender2.PixelFormat:=pf32bit;//TODO copy from screen canvas?

  FTaskbarHIcon:=LoadIcon(LoadLibraryEx('shell32.dll',0,$22),PChar(integer(40)));

  xShell:=nil;
  FGroupsSize:=0;
  FGroupsIndex:=0;
  FHandlesSize:=0;
  FHandlesIndex:=0;
  FHandlesTouched:=0;//GetTickCount?
  FHotHandle:=0;
  FHotGroup:=-1;
  FHotDropped:=false;
  FDropAuto:=true;

  ExGroupInitialize;
  FFirstShow:=true
end;

procedure TfrmSideSwitchMain.DoShow;
begin
  inherited;
  ShowWindow(Application.Handle,SW_HIDE);
  FHideTC:=GetTickCount;

  if FFirstShow then
   begin
    frmExList.Color:=FExGroupColor;
    frmExList.Font.Assign(Font);
    frmExList.PopupMenu:=pmExGroup;
    frmExList.lblDisplay.OnClick:=lblDisplayClick;
    frmExList.lblDisplay.OnMouseMove:=lblDisplayMouseMove;
    frmExList.lblDisplay.PopupMenu:=pmExGroup;
    FFirstShow:=false;
   end;
end;

procedure TfrmSideSwitchMain.DoDestroy;
begin
  inherited;
  if FMutex<>0 then CloseHandle(FMutex);
  FExGroupPrefixes.Free;
end;

procedure wDetectSwitch(hWinEventHook:THandle;event:DWORD;hwnd:HWND;
  idObject:integer;idChild:integer;idEventThread:DWORD;dwmsEventTime:DWORD); stdcall;
begin
  frmSideSwitchMain.DetectSwitch(hwnd);
end;

procedure wDetectMoveSize(hWinEventHook:THandle;event:DWORD;hwnd:HWND;
  idObject:integer;idChild:integer;idEventThread:DWORD;dwmsEventTime:DWORD); stdcall;
begin
  frmSideSwitchMain.FHotHandle:=0;//force update
  frmSideSwitchMain.DetectSwitch(hwnd);
end;

procedure wDetectClose(hWinEventHook:THandle;event:DWORD;hwnd:HWND;
  idObject:integer;idChild:integer;idEventThread:DWORD;dwmsEventTime:DWORD); stdcall;
begin
  if idObject=OBJID_WINDOW then
    frmSideSwitchMain.DetectClose(hwnd);
end;

procedure TfrmSideSwitchMain.ExGroupInitialize;
begin
  if FExGroup then
   begin
    if FExGroupShellPaths and (xShell=nil) then
     begin
      OleInitialize(nil);
      xShell:=CoShell.Create;
     end;
    if FHookSwitch=0 then
     begin
      FHookSwitch:=
        SetWinEventHook(EVENT_SYSTEM_FOREGROUND,EVENT_SYSTEM_FOREGROUND,0,
          wDetectSwitch,0,0,WINEVENT_OUTOFCONTEXT);
      FHookMoveSize:=
        SetWinEventHook(EVENT_SYSTEM_MOVESIZEEND,EVENT_SYSTEM_MOVESIZEEND,0,
          wDetectMoveSize,0,0,WINEVENT_OUTOFCONTEXT);
      FHookClose:=
        SetWinEventHook(EVENT_OBJECT_DESTROY,EVENT_OBJECT_DESTROY,0,
          wDetectClose,0,0,WINEVENT_OUTOFCONTEXT);
     end;
    UpdateLastKnownPaths;
   end
  else
   begin
    xShell:=nil;
    if FHookSwitch<>0 then
     begin
      UnhookWinEvent(FHookSwitch);
      UnhookWinEvent(FHookMoveSize);
      UnhookWinEvent(FHookClose);
      FHookSwitch:=0;
      FHookMoveSize:=0;
      FHookClose:=0;
     end;
   end;
end;

procedure TfrmSideSwitchMain.Settings1Click(Sender: TObject);
var
  r:TRegistry;
begin
  with TfrmSettings.Create(nil) do
    try
      udIconHeight.Position:=FIconHeight;
      udKeepShowing.Position:=FKeepShowingMS;
      udIconTimeout.Position:=FIconTimeoutMS;
      FontDialog1.Font.Assign(Self.Font);
      panClrMain.Color:=FColorMain;
      panClrVisible.Color:=FColorVisible;
      panClrMinimized.Color:=FColorMinimized;
      rgVisible.ItemIndex:=FShowVisible;
      rgMinimized.ItemIndex:=FShowMinimized;
      cbSwitchMirrored.Checked:=FSwitchMirrored;
      cbTaskBarNixTopMost.Checked:=FTaskBarNixTopMost;
      cbScreenTop.Checked:=FActivateTop;
      cbScreenLeft.Checked:=FActivateLeft;
      cbScreenRight.Checked:=FActivateRight;
      cbScreenBottom.Checked:=FActivateBottom;
      cbActivateHoldCtrl.Checked:=FActivateHoldCtrl;
      cbClock.Checked:=FShowClock;
      txtClock.Text:=FClockDTF;
      cbSpotlight.Checked:=FSpotlight;
      udSpotlight.Position:=FSpotlightPx;

      cbExGrouping.Checked:=FExGroup;
      panClrExGroup.Color:=FExGroupColor;
      cbExGroupShellPaths.Checked:=FExGroupShellPaths;
      txtExGroupPrefixes.Lines.Clear;
      txtExGroupPrefixes.Lines.AddStrings(FExGroupPrefixes);

      r:=TRegistry.Create;
      try
        //r.RootKey:=HKEY_CURRENT_USER;//assert default
        if r.OpenKeyReadOnly('\Software\Microsoft\Windows\CurrentVersion\Run') then
         begin
          if r.ValueExists('SideSwitch') then cbSessionBoot.Checked:=true;
          r.CloseKey;
         end;
      finally
        r.Free;
      end;
      if ShowModal=mrOk then
       begin
        FIconHeight:=udIconHeight.Position;
        Self.Font.Assign(FontDialog1.Font);
        FRender1.Canvas.Font.Assign(Self.Font);
        FRender2.Canvas.Font.Assign(Self.Font);
        FKeepShowingMS:=udKeepShowing.Position;
        FColorMain:=panClrMain.Color;
        FColorVisible:=panClrVisible.Color;
        FColorMinimized:=panClrMinimized.Color;
        FShowVisible:=rgVisible.ItemIndex;
        FShowMinimized:=rgMinimized.ItemIndex;
        FSwitchMirrored:=cbSwitchMirrored.Checked;
        FTaskBarNixTopMost:=cbTaskBarNixTopMost.Checked;
        FActivateTop:=cbScreenTop.Checked;
        FActivateLeft:=cbScreenLeft.Checked;
        FActivateRight:=cbScreenRight.Checked;
        FActivateBottom:=cbScreenBottom.Checked;
        FActivateHoldCtrl:=cbActivateHoldCtrl.Checked;
        FShowClock:=cbClock.Checked;
        FClockDTF:=txtClock.Text;
        FSpotlight:=cbSpotlight.Checked;
        FSpotlightPx:=udSpotlight.Position;
        FExGroup:=cbExGrouping.Checked;
        FExGroupColor:=panClrExGroup.Color;
        FExGroupShellPaths:=cbExGroupShellPaths.Checked;
        FExGroupPrefixes.Assign(txtExGroupPrefixes.Lines);
        frmExList.Color:=FExGroupColor;
        frmExList.Font.Assign(Self.Font);
        r:=TRegistry.Create;
        try
          //r.RootKey:=HKEY_CURRENT_USER;//assert default
          r.OpenKey('\Software\Double Sigma Programming\SideSwitch',true);
          r.WriteInteger('KeepShowingMS',FKeepShowingMS);
          r.WriteInteger('IconTimeoutMS',FIconTimeoutMS);
          r.WriteInteger('BorderMargin',FBorderMargin);
          r.WriteInteger('IconHeight',FIconHeight);
          r.WriteInteger('FontSize',Self.Font.Size);
          r.WriteString('FontName',Self.Font.Name);
          r.WriteBool('FontItalic',fsItalic in Self.Font.Style);
          r.WriteBool('FontBold',fsBold in Self.Font.Style);
          r.WriteInteger('FontColor',Self.Font.Color);
          r.WriteInteger('MainColor',FColorMain);
          r.WriteInteger('VisibleColor',FColorVisible);
          r.WriteInteger('MinimizedColor',FColorMinimized);
          r.WriteInteger('ShowVisible',FShowVisible);
          r.WriteInteger('ShowMinimized',FShowMinimized);
          r.WriteBool('SwitchMirrored',FSwitchMirrored);
          r.WriteBool('TaskBarNixTopMost',FTaskBarNixTopMost);
          r.WriteBool('ActivateTop',FActivateTop);
          r.WriteBool('ActivateLeft',FActivateLeft);
          r.WriteBool('ActivateRight',FActivateRight);
          r.WriteBool('ActivateBottom',FActivateBottom);
          r.WriteBool('ActivateHoldCtrl',FActivateHoldCtrl);
          r.WriteBool('ShowClock',FShowClock);
          r.WriteString('ClockDTF',FClockDTF);
          r.WriteBool('Spotlight',FSpotlight);
          r.WriteInteger('SpotlightPx',FSpotlightPx);
          r.WriteBool('ExGrouping',FExGroup);
          r.WriteInteger('ExGroupColor',FExGroupColor);
          r.WriteBool('ExGroupShellPaths',FExGroupShellPaths);
          r.WriteMultiString('ExGroupPrefixes',FExGroupPrefixes.ToStringArray);
          r.CloseKey;
          r.OpenKey('\Software\Microsoft\Windows\CurrentVersion\Run',true);
          if cbSessionBoot.Checked then
            r.WriteString('SideSwitch','"'+Application.ExeName+'"')
          else
            if r.ValueExists('SideSwitch') then r.DeleteValue('SideSwitch');
          r.CloseKey;
        finally
          r.Free;
        end;

        ExGroupInitialize;

       end;
    finally
      Free;
    end;
end;

procedure TfrmSideSwitchMain.btnHideClick(Sender: TObject);
begin
  Visible:=false;
end;

procedure TfrmSideSwitchMain.PopupMenu1Popup(Sender: TObject);
begin
  //FHideTC:=GetTickCount+FKeepShowingMS;
  FHideTC:=GetTickCount+5000;
end;

procedure TfrmSideSwitchMain.WMDisplayChange(var Msg: TWMDisplayChange);
var
  i:integer;
  r:TRect;
begin
  Monitor;//forces update of Screen.Monitor!
  //if FSwitchOnDisplayChange then TestListWindows;
  r:=Screen.DesktopRect;
  for i:=0 to Length(FBlackForms)-1 do
    if FBlackForms[i]<>nil then
      FBlackForms[i].BoundsRect:=r;
end;

var
  gTestList:string;

procedure TfrmSideSwitchMain.TestListWindows;
begin
  gTestList:='';
  EnumWindows(@DoTestWindow,0);
  with TFileStream.Create(FormatDateTime('yyyymmddhhnnss',Now)+'.log',fmCreate) do
    try
      Write(gTestList[1],Length(gTestList));
    finally
      Free;
    end;
end;

function TfrmSideSwitchMain.TestWindow(h: HWND): boolean;
const
  IsMini:array[boolean] of string=('+','-');
var
  t,u:WideString;
  wp:TWindowPlacement;
  r:TRect;
  hp:THandle;
begin
  hp:=GetWindowLong(h,GWL_HWNDPARENT);
  if IsWindowVisible(h) and ((hp=0) or (GetWindow(h,GW_OWNER)=0) or (
    ((GetWindowLong(h,GWL_EXSTYLE) and WS_EX_APPWINDOW)<>0) or
    ((GetWindowLong(hp,GWL_EXSTYLE) and WS_EX_APPWINDOW)<>0))) then
   begin
    SetLength(t,1024);
    SetLength(t,InternalGetWindowText(h,PWideChar(t),1023));
    SetLength(u,1024);
    SetLength(u,GetClassNameW(h,PWideChar(u),1023));
    if GetWindowPlacement(h,@wp) and GetWindowRect(h,r) then
      gTestList:=Format(
        '%s%.8x %.8x %.2x %.2x %.6d (%.6d,%.6d %.6d,%.6d) (%.6d,%.6d %.6d,%.6d) %s [%s] %s'#13#10,
        [gTestList,
        h,
        hp,
        wp.flags,
        wp.showCmd,
        GetWindowThreadProcessId(h,nil),
        wp.rcNormalPosition.Left,
        wp.rcNormalPosition.Top,
        wp.rcNormalPosition.Right,
        wp.rcNormalPosition.Bottom,
        r.Left,
        r.Top,
        r.Right,
        r.Bottom,
        IsMini[IsIconic(h)],
        u,
        t
      ]);
   end;
  Result:=true;
end;

procedure TfrmSideSwitchMain.NewBlack1Click(Sender: TObject);
var
  i,l:integer;
  f:TfrmBlack;
begin
  l:=Length(FBlackForms);
  i:=0;
  while (i<l) and (FBlackForms[i]<>nil) do inc(i);
  if i=l then
    SetLength(FBlackForms,l+1);
  f:=TfrmBlack.Create(Self);
  FBlackForms[i]:=f;
  f.BoundsRect:=FDesktopRect;
  f.OnDestroy:=BlackClose;
  f.Show;
end;

procedure TfrmSideSwitchMain.BlackClose(Sender: TObject);
var
  i,l:integer;
begin
  l:=Length(FBlackForms);
  i:=0;
  while (i<l) and (FBlackForms[i]<>Sender) do inc(i);
  if i<l then FBlackForms[i]:=nil;
end;

procedure TfrmSideSwitchMain.pmExGroupPopup(Sender: TObject);
begin
  FDropGroup:=FHotGroup;
  Removewindowfromgroup1.Enabled:=(FHotGroup<>-1) and (FHotHandle<>0);
  Removegroup1.Enabled:=FHotGroup<>-1;
end;

procedure TfrmSideSwitchMain.DetectSwitch(hwnd: THandle);
var
  hi,x,y:integer;
  wp:TWindowPlacement;
  s:array[0..MAX_PATH] of WideChar;
  wn:PWideChar;
begin
  //TODO: GetWindowPlacement and detect/update groups
  if (hwnd<>FHotHandle) and (hwnd<>frmExList.Handle) then
   begin
    wn:=@s[0];
    GetClassNameW(hwnd,wn,MAX_PATH);
    if (wn='CabinetWClass') and GetWindowPlacement(hwnd,@wp) then
     begin

      //known handle?
      hi:=LookupHandle(hwnd);
      FHotHandle:=hwnd;
      FDropAuto:=true;
      if hi=FHandlesIndex then
       begin
        FHotGroup:=-1;
        frmExList.lblDisplay.Caption:='(click here to add to a group)';
       end
      else
       begin
        FHotGroup:=FHandles[hi].g;
        //TODO: update FGroups[FHotGroup].wp?
        UpdateLastKnownPaths;//TODO: only once every X seconds?
        frmExList.lblDisplay.Caption:=GroupName(FHotGroup,hwnd);
       end;

      //update display
      if wp.showCmd=SW_SHOWMAXIMIZED then
       begin
        GetWindowRect(hwnd,wp.rcNormalPosition);
        FHotWidth:=DisplayWidthMaximized;
        frmExList.SetBounds(
          wp.rcNormalPosition.Right-DisplayWidthMaximized-32,
          wp.rcNormalPosition.Top+32,
          FHotWidth,DisplaySlotY);
       end
      else
       begin
        FHotWidth:=wp.rcNormalPosition.Right-wp.rcNormalPosition.Left-152;
        if FHotWidth<120 then FHotWidth:=120;
        x:=wp.rcNormalPosition.Left+8;
        y:=wp.rcNormalPosition.Top-DisplaySlotY-DisplayMarginY;
        if y<-3 then
         begin
          y:=-3;
          FHotWidth:=FHotWidth div 2;
          inc(x,FHotWidth);
         end;
        frmExList.SetBounds(x,y,FHotWidth,DisplaySlotY);
       end;
      frmExList.lblDisplay.SetBounds(2,2,FHotWidth-4,DisplayHeight);
      if not frmExList.Visible then
       begin
        frmExList.Show;
        ShowWindow(Application.Handle,SW_HIDE);
       end;
      FHotDropped:=false;

     end
    else
     begin
      frmExList.Hide;
      FHotHandle:=0;
      FHotGroup:=-1;
     end;
   end;
end;

procedure TfrmSideSwitchMain.DetectClose(hwnd: THandle);
var
  hi:integer;
begin
  //assert FHotHandle<>0
  hi:=LookupHandle(hwnd);
  if hi<FHandlesIndex then
   begin
    FHandles[hi].h:=0;
    FHandles[hi].g:=-1;
    FHandles[hi].p:='';
    FHotHandle:=0;//force update
    PostMessage(Handle,WM_DetectSwitch,0,0);
   end;
end;

function TfrmSideSwitchMain.GroupName(gi: integer; h1: THandle): string;
var
  hi,c,n:integer;
begin
  c:=0;
  n:=0;
  Result:='';
  for hi:=0 to FHandlesIndex-1 do
    if FHandles[hi].g=gi then
     begin
      Result:=Result+'  '+FHandles[hi].p;
      inc(c);
      if (h1<>0) and (h1=FHandles[hi].h) then n:=c;
     end;
  if h1=0 then
    Result:='#'+IntToStr(c)+Result
  else
    Result:='['+IntToStr(n)+'/'+IntToStr(c)+']'+Result;
end;

procedure TfrmSideSwitchMain.tiExGroupTimer(Sender: TObject);
var
  p:TPoint;
begin
  if FHotDropped then
   begin
    p:=frmExList.ScreenToClient(Mouse.CursorPos);
    if (p.X<0) or (p.Y<0) or
      (p.X>frmExList.ClientWidth) or (p.Y>frmExList.ClientHeight) then
     begin
      inc(FDropTimeout);
      if FDropTimeout>=AutoRollUpTimerCount then
        ResetDropDown(true);
     end
    else
      FDropTimeout:=0;
   end;
end;

procedure TfrmSideSwitchMain.lblListClick(Sender: TObject);
var
  gi,hi:integer;
  h:THandle;
begin
  if FHotGroup=-1 then
   begin
    gi:=(Sender as TLabel).Tag;
{
    hi:=LookupHandle(FHotHandle);
    if hi=FHandlesIndex then //assert hi=FHandlesIndex
}
     begin
      if FHandlesIndex=FHandlesSize then
       begin
        inc(FHandlesSize,32);//grow step
        SetLength(FHandles,FHandlesSize);
       end;
      FHandles[FHandlesIndex].h:=FHotHandle;
      FHandles[FHandlesIndex].g:=gi;
      FHandles[FHandlesIndex].p:='...';//see UpdateLastKnownPaths
      FHandles[FHandlesIndex].t:=FHandlesTouched-1;
      inc(FHandlesIndex);
     end;

    //add to group
    if gi=FGroupsIndex then
     begin
      //new group
      if FGroupsIndex=FGroupsSize then
       begin
        inc(FGroupsSize,4);//grow step
        SetLength(FGroups,FGroupsSize);
       end;
      //FGroups[gi].?
      GetWindowPlacement(FHotHandle,@FGroups[gi].wp);
      inc(FGroupsIndex);
     end
    else
     begin
      //existing group

      SetWindowPlacement(FHotHandle,@FGroups[gi].wp);

     end;
    //FHandles[hi].g:=gi;//see above!

    //force update display
    FHotHandle:=0;
    PostMessage(Handle,WM_DetectSwitch,0,0);
   end
  else
   begin
    gi:=FHotGroup;
    hi:=FLabels[(Sender as TLabel).Tag].val;
    ResetDropdown(true);

    //switch to window
    h:=FHandles[hi].h;
    SetForegroundWindow(h);
    SetWindowPlacement(h,@FGroups[gi].wp);//?

   end;
end;

procedure TfrmSideSwitchMain.lblDisplayClick(Sender: TObject);
begin
  if FHotDropped then
   begin
    ResetDropDown(false);
    PostMessage(Handle,WM_DetectSwitch,0,0);
   end
  else
    DropDown;
end;

procedure TfrmSideSwitchMain.lblDisplayMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
begin
  if FDropAuto and not(FHotDropped) then DropDown;
end;

procedure TfrmSideSwitchMain.SetLabel(li, Value: integer;
  const Display: string);
var
  lbl:TLabel;
begin
  //assert li<=FLabelsIndex
  if li=FLabelsIndex then
   begin
    if FLabelsIndex=FLabelsSize then
     begin
      inc(FLabelsSize,32);//grow step
      SetLength(FLabels,FLabelsSize);
     end;
    lbl:=TLabel.Create(frmExList);
    lbl.AutoSize:=false;
    lbl.ShowAccelChar:=false;
    lbl.PopupMenu:=pmExGroup;
    lbl.Tag:=FLabelsIndex;
    lbl.OnClick:=lblListClick;
    lbl.Parent:=frmExList;
    FLabels[FLabelsIndex].lbl:=lbl;
    inc(FLabelsIndex);
   end;
  FLabels[li].val:=Value;
  FLabels[li].lbl.Caption:=Display;
  FLabels[li].lbl.SetBounds(2,li*20+22,FHotWidth-4,18);
end;

function TfrmSideSwitchMain.LookupHandle(h: THandle): integer;
begin
  //TODO: AB-lookup... store sorted...
  Result:=0;
  while (Result<FHandlesIndex) and (FHandles[Result].h<>h) do inc(Result);
end;

procedure TfrmSideSwitchMain.UpdateLastKnownPaths;
const
  sSize=1024;
var
  wl,w:OleVariant;
  i,hi:integer;
  s:array[0..sSize] of WideChar;
  DoCleanup:boolean;
begin
  inc(FHandlesTouched);//FHandlesTouched:=GetTickCount?
  if FExGroupShellPaths then
   begin

    if xShell=nil then xShell:=CoShell.Create;
    DoCleanup:=true;
    try
      wl:=xShell.Windows;//TODO: find out which interface!
      for i:=0 to wl.Count-1 do
       begin
        w:=wl.Item(i);
        hi:=LookupHandle(w.HWND);
        if hi<FHandlesIndex then
         begin
          //TODO: replace with explicit interface calls! (ShDocVW?)
          FHandles[hi].p:=w.Document.Folder.Self.Path;
          FHandles[hi].t:=FHandlesTouched;
         end;
       end;
    except
      //ignore pointer errors
      //FShell:=nil//?
      DoCleanup:=false;
    end;

   end
  else
   begin

    DoCleanup:=false;
    for hi:=0 to FHandlesIndex-1 do
      if FHandles[hi].h<>0 then
        if InternalGetWindowText(FHandles[hi].h,@s[0],sSize-1)<>0 then
         begin
          FHandles[hi].p:=s;
          FHandles[hi].t:=FHandlesTouched;
          DoCleanup:=true;
         end;

   end;
  if DoCleanup then
    for hi:=0 to FHandlesIndex-1 do
      if FHandles[hi].t<>FHandlesTouched then
       begin
        FHandles[hi].h:=0;
        FHandles[hi].g:=-1;
        FHandles[hi].p:='';
       end;
end;

procedure TfrmSideSwitchMain.DropDown;
var
  gi,hi,i:integer;
begin
  if FHotGroup=-1 then
   begin
    //add to a group
    frmExList.lblDisplay.Caption:='(add to a group:)';
    //UpdateLastKnownPaths;?

    for gi:=0 to FGroupsIndex-1 do
      SetLabel(gi,0,GroupName(gi,0));
    SetLabel(FGroupsIndex,0,'(new group)');
    frmExList.Height:=DisplaySlotY*(FGroupsIndex+2);

   end
  else
   begin
    //list group

    i:=0;
    for hi:=0 to FHandlesIndex-1 do
      if FHandles[hi].g=FHotGroup then
       begin
        SetLabel(i,hi,FHandles[hi].p);
        inc(i);
       end;
    frmExList.Height:=DisplaySlotY*(i+1);

    //TODO: '(drop from group)'? '(move to group)'?

   end;
  FHotDropped:=true;
  tiExGroup.Enabled:=true;
  FDropTimeout:=0;
end;

procedure TfrmSideSwitchMain.Removegroup1Click(Sender: TObject);
var
  hi:integer;
begin
  //assert FDropGroup<>-1
  if MessageBox(GetDesktopWindow,'Are you sure to remove the group and release the windows?',
    'SideSwitch',MB_OKCANCEL or MB_ICONQUESTION)=idOk then
   begin
    for hi:=0 to FHandlesIndex-1 do
      if FHandles[hi].g=FDropGroup then
       begin
        FHandles[hi].h:=0;
        FHandles[hi].g:=-1;
        FHandles[hi].p:='';
       end;
    //FGroups[FHotGroup].?

    if FDropGroup=FGroupsIndex-1 then dec(FGroupsIndex);
    //TODO: else move the others up (or mark group-slot as 'free')

   end;
  FHotHandle:=0;//force update
  PostMessage(Handle,WM_DetectSwitch,0,0);
end;

procedure TfrmSideSwitchMain.Removewindowfromgroup1Click(Sender: TObject);
var
  hi:integer;
begin
  //assert FHotHandle<>0
  hi:=LookupHandle(FHotHandle);
  if hi<FHandlesIndex then
   begin
    FHandles[hi].h:=0;
    FHandles[hi].g:=-1;
    FHandles[hi].p:='';
    FHotHandle:=0;//force update
    PostMessage(Handle,WM_DetectSwitch,0,0);
   end;
end;

procedure TfrmSideSwitchMain.ResetDropDown(AllowAutoDrop: boolean);
begin
  frmExList.Height:=DisplaySlotY;
  FHotDropped:=false;
  tiExGroup.Enabled:=false;
  FDropAuto:=AllowAutoDrop;
end;

procedure TfrmSideSwitchMain.WMDetectSwitch(var Msg: TMessage);
begin
  DetectSwitch(GetForegroundWindow);
end;

procedure TfrmSideSwitchMain.Updategroupwindowposition1Click(Sender: TObject);
var
  hi,gi:integer;
begin
  //assert FHotHandle<>0
  hi:=LookupHandle(FHotHandle);
  if hi<FHandlesIndex then gi:=FHandles[hi].g else gi:=-1;
  if gi<>-1 then
    Win32Check(GetWindowPlacement(FHotHandle,@FGroups[gi].wp));
end;

end.
