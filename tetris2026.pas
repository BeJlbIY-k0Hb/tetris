program tetris26.pas;

uses crt, math, sysutils, dateutils;

type
    vec = (x, y);
    coordinates = array[vec] of integer; 

type
    figsize = 1..4;
    figline = array[figsize] of boolean;
    figmatrix = array[figsize] of figline;

type
    FigObj = record
        place: coordinates;
        shape: figmatrix;
        skin: char;
    end;

type
    ScreenConst = record
        SH, SW: integer;
    end;

type
    PlayField = record
        place: coordinates

function rising(lowbound, num, highbound: integer): boolean;
begin
    rising := (num >= lowbound) and (num <= highbound);
end;

procedure GenPosFig(var loc: coordinates; var ScreenInfo: ScreenConst);
var
    posx, posy: integer;
begin
    posx := random(ScreenInfo.SW - 3) + 1;
    loc[x] := posx;
    loc[y] := -5;
end;

procedure GenSkinFig(var c: char);
var
    charId: integer;
begin
    {charId := random(6*16 - 1) + 33;
    c := chr(charId);}
    c := '#';
end;

procedure GenShapeFig(var m: figmatrix);
var
    randdeg: integer;
    dirvector: coordinates;
    freespace: boolean;
    posx, posy: integer;
    i: integer;
begin
    posx := random(4) + 1;
    posy := random(4) + 1;
    for i := 1 to 4 do
    begin
        repeat
        begin
            randdeg := random(4) * 90;
            dirvector[x] := round(cos(degtorad(randdeg)));
            dirvector[y] := round(sin(degtorad(randdeg)));
            if (posx + dirvector[x] >= 1) and (posx + dirvector[x] <= 4) and (posy + dirvector[y] >= 1) and (posy + dirvector[y] <= 4) then
                freespace := not m[posx + dirvector[x]][posy + dirvector[y]]
            else
                freespace := False;
        end
        until freespace;
        posx := posx + dirvector[x];
        posy := posy + dirvector[y];
        m[posx][posy] := True;
    end;
end;

procedure GenShape2Fig(var m: figmatrix);
var
    randdeg: integer;
    dirvector: coordinates;
    freespace: boolean;
    posx, posy: integer;
    bricks: integer;

begin
    {amount of True-s in the matrix}
    bricks := 0;

    {just position in the matrix}
    posx := random(4) + 1;
    posy := random(4) + 1;

    while bricks < 4 do
    begin
        {random direction to move from current position}
        randdeg := random(4) * 90;
        dirvector[x] := round(cos(degtorad(randdeg)));
        dirvector[y] := round(sin(degtorad(randdeg)));

        if rising(1, posx + dirvector[x], 4) and rising(1, posy + dirvector[y], 4) then
        begin
            posx := posx + dirvector[x];
            posy := posy + dirvector[y];

            freespace := not m[posy][posx];
            if freespace then
            begin
                m[posy][posx] := True;
                bricks := bricks + 1;
            end;
        end;
    end
end;


procedure printfig(var f: FigObj; var ScreenInfo: ScreenConst);
var
    i, j: integer;
begin
    for i := 1 to 4 do
    begin
        for j := 1 to 4 do
        begin
            if rising(1, f.place[x] - 1 + j, ScreenInfo.SW) and rising(1, f.place[y] - 1 + i, ScreenInfo.SH) then
            begin
                GotoXY(f.place[x] - 1 + j, f.place[y] - 1 + i);
                if f.shape[i][j] then
                    write(f.skin)
            end;
        end;
    end;
    GotoXY(1,1);
end;

procedure zeroinit(var f: figmatrix);
var
    i, j: integer;
begin
    for i := 1 to 4 do
    begin
        for j := 1 to 4 do
            f[i][j] := False;
    end;
end;

function transp(var f: figmatrix): figmatrix;
var
    res: figmatrix;
    i, j: integer;
begin
    for i := 1 to 4 do
    begin
        for j := 1 to 4 do
            res[i][j] := f[j][i];
    end;

    transp := res;
end;

function mirror(var f: figmatrix): figmatrix;
var
    res: figmatrix;
    i, j: integer;
begin
    for i := 1 to 4 do
    begin
        for j := 1 to 4 do
            res[i][j] := f[i][5-j];
    end;

    mirror := res;
end;

function isFvector(var fml: figline): boolean;
var
    i: integer;
    res: boolean;
begin
    res := True;
    for i := 1 to 4 do
        res := res and (not fml[i]);

    isFvector := res;
end;

function gravity(var f: figmatrix): figmatrix;
var
    res: figmatrix;
    linenum, gravitylinenum: integer;
begin
    zeroinit(res);
    gravitylinenum := 4;
    for linenum := 4 downto 1 do 
    begin
        if not isFvector(f[linenum]) then
        begin
            res[gravitylinenum] := f[linenum];
            gravitylinenum := gravitylinenum - 1;
        end;
    end;

    gravity := res;
end;

procedure rotateCw(var f: figmatrix);
begin
    f := transp(f);
    f := mirror(f);
    f := gravity(f);
end;

procedure FigObjInit(var f: FigObj; var ScreenInfo: ScreenConst);
begin
    GenPosFig(f.place, ScreenInfo);
    GenShape2Fig(f.shape);
    
    gravity(f.shape);
    rotateCW(f.shape);   {to place in low left corner}

    GenSkinFig(f.skin);
end;

procedure ScreenInit(var ScreenInfo: ScreenConst);
begin
    ScreenInfo.SW := ScreenWidth;
    ScreenInfo.SH := ScreenHeight;
end;

procedure FigMove(var loc: coordinates; xm, ym: integer; var ScreenInfo: ScreenConst);
begin
    if rising (1, loc[x] + xm, ScreenInfo.SW - 3) then
        loc[x] := loc[x] + xm;
    loc[y] := loc[y] + ym;
end;

var
    game_exit: boolean;
    k: char;
    f1: FigObj;
    ScreenInfo: ScreenConst;
    movetimepoint: TDateTime;

begin
    randomize;

    game_exit := False;
    ScreenInit(ScreenInfo);
    FigObjInit(f1, ScreenInfo);
    movetimepoint := Now;
    clrscr;
    printfig(f1, ScreenInfo);



    while not game_exit do
    begin

        if MilliSecondsBetween(movetimepoint, Now) >= 1000 then
        begin
            clrscr;
            FigMove(f1.place, 0, 1, ScreenInfo);
            if f1.place[y] > (ScreenInfo.SH - 4) then
            begin
                game_exit := True;
                continue;
            end;
            printfig(f1, ScreenInfo);
            movetimepoint := Now;
        end;

        if KeyPressed then
        begin 
            k := ReadKey;
            if k = #32 then
                game_exit := True;
            if k = #0 then
            begin
                k := ReadKey;
                case k of
                    {up}
                    #72:
                    begin
                        rotateCW(f1.shape);
                        clrscr;
                        printfig(f1, ScreenInfo);
                    end;
                    {down}
                    #80:
                    begin
                        FigMove(f1.place, 0, 1, ScreenInfo);
                        if f1.place[y] > (ScreenInfo.SH - 4) then
                        begin
                            game_exit := True;
                            continue;
                        end;
                        clrscr;
                        printfig(f1, ScreenInfo);
                        movetimepoint := Now;
                    end;
                    {left}
                    #75:
                    begin
                        FigMove(f1.place, -1, 0, ScreenInfo);
                        clrscr;
                        printfig(f1, ScreenInfo);
                    end;
                    {right}
                    #77:
                    begin
                        FigMove(f1.place, 1, 0, ScreenInfo);
                        clrscr;
                        printfig(f1, ScreenInfo);
                    end;
                end;
            end;
        end;
    end;

    {clrscr;}
    {delay(1000);}
end.
