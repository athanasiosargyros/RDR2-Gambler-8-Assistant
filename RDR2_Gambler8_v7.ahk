#Requires AutoHotkey v1.1.35+
#NoEnv
#SingleInstance Force
SetBatchLines, -1
CoordMode, Pixel, Client
CoordMode, ToolTip, Client
global templates := [[962072674304,824633720832,549755813888,549755813888,16926237552,34240259056,26245915584,60337218432,60337218432,60337218432,60337218432,60337218432,60337218432,60606702464,34233901952,16915587968],[64424509440,60129542144,60129542144,120259084288,103612385053,791345858335,1031738196750,1031603979020,962884502284,962884502284,962884502284,962884502284,962884503308,962884503308,1031863926686,1031324892062]]
if (A_Args[1] = "/check") {
    VarSetCapacity(buf,9600,0)
    FileAppend, % "black " MatchTurn(&buf) "`n", *
    VarSetCapacity(buf,9600,255)
    FileAppend, % "white " MatchTurn(&buf) "`n", *
    for i, path in A_Args {
        if (i=1)
            continue
        f := FileOpen(path,"r")
        if (!f || f.Length != 3638)
            ExitApp, 2
        f.Pos := 54
        VarSetCapacity(raw,3584)
        f.RawRead(raw,3584)
        f.Close()
        VarSetCapacity(buf,9600,0)
        Loop, 16
            DllCall("RtlMoveMemory","Ptr",&buf+400*(A_Index+2)+80,"Ptr",&raw+224*(A_Index-1),"UPtr",224)
        FileAppend, % "sample " i-1 " score " MatchTurn(&buf) "`n", *
    }
    rc := TestBet()
    if rc
        ExitApp, % rc
    rc := TestHit()
    if rc
        ExitApp, % rc
    ExitApp, % TestInsurance()
}
SetKeyDelay, 30, 95
count := peak := enabled := locked := stable := sent := 0
stands := autoHit := pending := hits := hitFrames := 0
handHits := missing := away := 0
declines := declined := insuranceFrames := 0
SetTimer, Detect, 250
return

^!F12::ExitApp
#IfWinActive ahk_exe RDR2.exe
F9::
if (enabled && Ready()) {
    autoHit := !autoHit
    hitFrames := 0
}
KeyWait, F9
return

F8::
declined := insuranceFrames := 0
handHits := missing := away := 0
autoHit := pending := hitFrames := 0
if enabled {
    enabled := stable := 0
    reference := ""
} else if Ready() {
    ; User confirms the visible Place Bet (2 cents) amount by pressing F8.
    reference := (Grab(1660,850,210,140)=0) ? Grab(1660,900,210,90) : ""
    enabled := IsObject(reference)
    stable := locked := 0
    failed := !enabled
}
KeyWait, F8
return
#IfWinActive

Detect:
Critical
if !WinActive("ahk_exe RDR2.exe") {
    ToolTip,,,, 2
    count := stable := enabled := autoHit := pending := hitFrames := 0
    return
}
if !Ready() {
    enabled := stable := 0
    autoHit := pending := hitFrames := 0
    ToolTip, V7 - requires 1920 x 1080, 48, 395, 2
    return
}
score := Grab(140,1025,100,24)
count := score>=86 ? Min(2,count+1) : 0
peak := Max(peak,score)
msg := score<0 ? "Capture error" : (count=2 ? "YOUR TURN" : "Waiting")
mode := failed ? "F8 failed - check Place Bet" : "OFF - F8 at Place Bet 2c"
if enabled {
    ins := score>=0 && score<86 ? Grab(1660,850,210,140) : -1
    if (ins=1)
        msg := "Insurance"
    if InsuranceEvent(insuranceFrames,declined,ins,autoHit && pending=1 && handHits=0) {
        if (Ready() && !GetKeyState("Alt") && !GetKeyState("Ctrl") && !GetKeyState("Shift") && !GetKeyState("LWin") && !GetKeyState("RWin") && !GetKeyState("f")) {
            SendEvent, {sc021}
            declines++
        } else
            declined := 0
    }
    bet := ins=0 && score>=0 && score<86 ? Grab(1660,900,210,90) : -1
    match := SameBet(reference,bet)
    if NextBet(locked,stable,away,match,IsObject(bet) ? 0 : (bet=0)) {
        if (Ready() && !GetKeyState("Alt") && !GetKeyState("Ctrl") && !GetKeyState("Shift") && !GetKeyState("LWin") && !GetKeyState("RWin")) {
            SendEvent, {Enter}
            sent++
            declined := insuranceFrames := 0
            pending := 1, hitFrames := 0, missing := 0, handHits := 0
        } else
            enabled := 0
    }
    buttonsNow := (enabled && pending && score>=0) ? Grab(1832,956,31,79) : -1
    if NextHit(pending,hitFrames,missing,buttonsNow,count=2,autoHit) {
        if (Ready() && !GetKeyState("Alt") && !GetKeyState("Ctrl") && !GetKeyState("Shift") && !GetKeyState("LWin") && !GetKeyState("RWin") && !GetKeyState("h") && !GetKeyState("s")) {
            action := G8Action(handHits,pending)
            if (action="H") {
                SendEvent, {sc023}
                hits++
            } else {
                SendEvent, {sc01F}
                stands++
            }
        }
    }
    mode := !enabled ? "OFF" : (pending=2 ? "Wait for deal" : "ON")
}
if WinActive("ahk_exe RDR2.exe")
    ToolTip, % "V7  " msg "  " score "%   Max " peak "%   |   " mode "   |   Enter x" sent "  F x" declines "   H x" hits "  S x" stands "   Hand " handHits "/3   F9 G8 " (enabled && autoHit ? "ON" : "OFF"), 48, 395, 2
return

InsuranceEvent(ByRef frames,ByRef done,ins,armed) {
    frames := (armed && !done && ins=1) ? frames+1 : 0
    if (frames<3)
        return false
    frames := 0, done := 1
    return true
}

; Local 210x140 green-channel patch. Allow small HUD shifts.
InsuranceMask(p) {
    ; Amount up/down at y874, F at y923 and Return at y971.
    for _,xy in [[139,13],[162,35],[176,13],[198,35],[176,62],[198,83],[176,110],[198,132]]
        if (NumGet(p+0,4*(210*xy[2]+xy[1])+1,"UChar")<155)
            return 0
    ; A possible insurance menu always blocks Enter. Only send F with
    ; a dark F stem, top arm, clear bottom right and a visible label.
    stem := top := foot := label := 0
    Loop, 16 {
        y := 64+A_Index
        Loop, 12 {
            x := 180+A_Index
            if (NumGet(p+0,4*(210*y+x)+1,"UChar")<110) {
                stem += (x<=186)
                top += (y<=69)
                foot += (y>=76 && x>=188)
            }
        }
        Loop, 76
            label += (NumGet(p+0,4*(210*y+78+A_Index)+1,"UChar")>170)
    }
    return (stem>=12 && top>=5 && foot<=4 && label>=100) ? 1 : 2
}

TestInsurance() {
    VarSetCapacity(img,117600,0)
    if InsuranceMask(&img)
        return 20
    for _,r in [[135,9,31,31],[171,9,31,31],[171,57,31,31],[171,106,31,31],[80,66,33,10]]
        PaintRect(&img,r,255)
    if (InsuranceMask(&img)!=2)
        return 21
    for _,r in [[183,66,2,13],[183,66,6,2],[183,72,5,2]]
        PaintRect(&img,r,0)
    if (InsuranceMask(&img)!=1)
        return 22
    frames := n := 0
    Loop, 2 {
        done := 0
        Loop, 10
            n += InsuranceEvent(frames,done,1,0)
        for _,v in [1,1,0,1,2,1,1,1,1,0,1,1,1]
            n += InsuranceEvent(frames,done,v,1)
        if (n!=A_Index)
            return 23
    }
    PaintRect(&img,[135,9,31,31],0)
    if InsuranceMask(&img)
        return 24
    FileAppend, % " | Insurance OK, F count " n " scan " GetKeySC("vk46"), *
    return 0
}

PaintRect(p,r,value) {
    Loop, % r[4] {
        y := r[2]+A_Index-1
        Loop, % r[3]
            NumPut(value,p+0,4*(210*y+r[1]+A_Index-1)+1,"UChar")
    }
}

G8Action(ByRef handHits,ByRef pending) {
    if (handHits<3) {
        handHits++
        return "H"
    }
    pending := 0
    return "S"
}

NextBet(ByRef lock,ByRef stable,ByRef away,match,absent) {
    ; A natural or a dealer blackjack can skip the player's turn entirely.
    away := (lock && absent) ? away+1 : 0
    if (away>=12)
        lock := away := 0
    return Advance(lock,stable,match)
}

; 0 idle, 1 armed, 2 wait for both action prompts to disappear.
NextHit(ByRef state,ByRef frames,ByRef missing,buttons,turn,on) {
    if (state=2) {
        missing := (buttons=0) ? missing+1 : 0
        if (missing>=2)
            state := 1, missing := 0
        return false
    }
    frames := (state=1 && on && turn && buttons=1) ? frames+1 : 0
    if (frames<2)
        return false
    state := 2, frames := missing := 0
    return true
}

; White key caps for Stand and Hit, separated by a dark gap.
Buttons(p) {
    for _,y in [0,48] {
        for _,xy in [[3,4],[27,4],[3,26],[27,26]] {
            if (NumGet(p+0,4*((y+xy[2])*31+xy[1])+1,"UChar")<155)
                return 0
        }
        dark := 0
        Loop, 17 {
            off := 4*((y+6+A_Index)*31+8)+1
            Loop, 15 {
                if (NumGet(p+0,off,"UChar")<100)
                    dark++
                off += 4
            }
        }
        if (dark<10 || dark>150)
            return 0
    }
    return NumGet(p+0,4*(39*31+15)+1,"UChar")<145
}

TestHit() {
    VarSetCapacity(img,9796,0)
    if Buttons(&img)
        return 5
    for _,y in [0,48] {
        Loop, 31 {
            r := A_Index-1
            Loop, 31
                NumPut((r>=8 && r<=22 && A_Index>=13 && A_Index<=17) ? 0 : 255,img,4*((y+r)*31+A_Index-1)+1,"UChar")
        }
    }
    if !Buttons(&img)
        return 6
    state := n := missing := total := 0
    Loop, 10
        total += NextHit(state,n,missing,1,1,1)
    if total
        return 7
    state := 1
    Loop, 4 {
        k := A_Index
        Loop, 20
            total += NextHit(state,n,missing,1,1,1)
        for _,v in [0,1,1,-1,-1,1,1]
            total += NextHit(state,n,missing,v,1,1)
        if (total!=k || state!=2)
            return 8
        Loop, 3
            total += NextHit(state,n,missing,0,1,1)
        Loop, 5 {
            total += NextHit(state,n,missing,1,0,1)
            total += NextHit(state,n,missing,1,1,0)
        }
        if (total!=k || state!=1)
            return 9
    }
    lock := stable := away := bets := 0
    Loop, 3 {
        k := A_Index
        Loop, 20
            bets += NextBet(lock,stable,away,1,0)
        Loop, 15
            bets += NextBet(lock,stable,away,0,1)
        if (bets!=k || lock)
            return 10
    }
    for _,expected in ["HHHS","H","HH","HHH","", "HHHS"] {
        state := 1, n := missing := hand := 0, actual := ""
        Loop, % StrLen(expected) {
            Loop, 10 {
                if NextHit(state,n,missing,1,1,1)
                    actual .= G8Action(hand,state)
            }
            Loop, 4
                NextHit(state,n,missing,0,1,1)
        }
        Loop, 10 {
            if NextHit(state,n,missing,0,0,1)
                actual .= G8Action(hand,state)
        }
        if (actual!=expected || hand>3)
            return 11
        if (expected="HHHS" && state!=0)
            return 12
    }
    FileAppend, % " | G8 HHHS and early endings OK | Bet cycles OK " bets " | S scan " GetKeySC("vk53"), *
    return 0
}

Advance(ByRef lock,ByRef n,match) {
    n := (!lock && match) ? n+1 : 0
    if (n<3)
        return false
    lock := 1, n := 0
    return true
}

Grab(x,y,w,h) {
dc := DllCall("GetDC","Ptr",0,"Ptr")
mem := DllCall("CreateCompatibleDC","Ptr",dc,"Ptr")
VarSetCapacity(info,40,0)
NumPut(40,info,0,"UInt"), NumPut(w,info,4,"Int"), NumPut(-h,info,8,"Int")
NumPut(1,info,12,"UShort"), NumPut(32,info,14,"UShort")
bits := 0
bm := DllCall("CreateDIBSection","Ptr",dc,"Ptr",&info,"UInt",0,"PtrP",bits,"Ptr",0,"UInt",0,"Ptr")
prev := DllCall("SelectObject","Ptr",mem,"Ptr",bm,"Ptr")
VarSetCapacity(pt,8,0)
NumPut(x,pt,0,"Int"), NumPut(y,pt,4,"Int")
ok := dc && mem && bm && bits && prev && DllCall("ClientToScreen","Ptr",WinActive("ahk_exe RDR2.exe"),"Ptr",&pt)
if ok
    ok := DllCall("BitBlt","Ptr",mem,"Int",0,"Int",0,"Int",w,"Int",h,"Ptr",dc,"Int",NumGet(pt,0,"Int"),"Int",NumGet(pt,4,"Int"),"UInt",0xCC0020)
DllCall("GdiFlush")
result := ok && Ready() ? (x=140 ? MatchTurn(bits) : (x=1832 ? Buttons(bits) : (y=850 ? InsuranceMask(bits) : BetMask(bits)))) : -1
DllCall("SelectObject","Ptr",mem,"Ptr",prev)
DllCall("DeleteObject","Ptr",bm)
DllCall("DeleteDC","Ptr",mem)
DllCall("ReleaseDC","Ptr",0,"Ptr",dc)


return result
}

; Green channel of a 210 x 90 rectangle. Test arrow and Enter key backgrounds.
BetMask(p) {
    for _,pos in [[1799,910],[1823,933],[1835,910],[1858,933],[1835,959],[1859,959],[1859,982]] {
        if (NumGet(p+0,4*((pos[2]-900)*210+pos[1]-1660)+1,"UChar")<155)
            return 0
    }
    ; White label, amount and dark Enter symbol are checked independently.
    out := []
    for _,part in [[1666,957,112,26],[1788,957,29,26],[1834,959,27,24]] {
        n := 0, pattern := ""
        Loop, % part[4] {
            off := 4*((part[2]-900+A_Index-1)*210+part[1]-1660)+1
            Loop, % part[3] {
                v := NumGet(p+0,off,"UChar")
                b := part[1]=1834 ? v<95 : v>165
                n += b, pattern .= b, off += 4
            }
        }
        if (n<35 || n>StrLen(pattern)*0.72)
            return 0
        out.Push(pattern)
    }
    return out
}

SameBet(a,b) {
    if (!IsObject(a) || !IsObject(b))
        return false
    for i,limit in [95,14,24] {
        left := a[i], right := b[i], diff := 0
        Loop, % StrLen(left) {
            if (SubStr(left,A_Index,1)!=SubStr(right,A_Index,1))
                diff++
            if (diff>limit)
                return false
        }
    }
    return true
}

TestBet() {
    VarSetCapacity(img,75600,0)
    if IsObject(BetMask(&img))
        return 1
    Loop, 18900
        NumPut(Mod(A_Index,3) ? 250 : 0,img,4*(A_Index-1)+1,"UChar")
    for _,pos in [[1799,910],[1823,933],[1835,910],[1858,933],[1835,959],[1859,959],[1859,982]]
        NumPut(255,img,4*((pos[2]-900)*210+pos[1]-1660)+1,"UChar")
    a := BetMask(&img)
    if !SameBet(a,BetMask(&img))
        return 2
    Loop, 26
        NumPut(0,img,4*((57+A_Index-1)*210+130)+1,"UChar")
    if SameBet(a,BetMask(&img))
        return 3
    lock := n := total := 0
    Loop, 20
        total += Advance(lock,n,1)
    if (total!=1 || !lock)
        return 4
    FileAppend, Bet tests OK, *
    return 0
}

Ready() {
    id := WinActive("ahk_exe RDR2.exe")
    VarSetCapacity(rect,16,0)
    return id && DllCall("GetClientRect","Ptr",id,"Ptr",&rect) && NumGet(rect,8,"Int")=1920 && NumGet(rect,12,"Int")=1080
}


; Match a 40 x 16 binary glyph mask at any offset in a 100 x 24 capture.
MatchTurn(p) {
    rows := []
    Loop, 24 {
        row := [], v := 0, off := (A_Index-1)*400+1
        Loop, 100 {
            v := ((v<<1) & 0xFFFFFFFFFF) | (NumGet(p+0,off,"UChar")<115)
            off += 4
            if (A_Index>=40)
                row.Push(v)
        }
        rows.Push(row)
    }
    best := 640
    for _,mask in templates {
        Loop, 9 {
            y := A_Index-1
            Loop, 61 {
                x := A_Index, errors := 0
                Loop, 16 {
                    v := rows[y+A_Index][x] ^ mask[A_Index]
                    while (v) {
                        v := v & (v-1)
                        errors++
                    }
                    if (errors>=best)
                        break
                }
                best := Min(best,errors)
                if (best=0)
                    return 100
            }
        }
    }
    return Round(100*(640-best)/640)
}
