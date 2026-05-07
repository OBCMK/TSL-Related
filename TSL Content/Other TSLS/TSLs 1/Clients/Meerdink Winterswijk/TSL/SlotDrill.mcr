#Version 7
#BeginDescription
TSL to create slot, house and drillings via parameters

"change side"                       -> to change side of drillings
"description"                         -> text for symbol
"width for slot"                       -> value for slot in beam X direction
"depth for slot"                     -> value for slot in beam Z direction
"thickness for slot"              -> value for slot in beam Y direction
"width for front mill"              -> value for mill in beam Y direction
"height for front mill"           -> value for mill in beam Z direction
"depth for front mill"            -> value for mill in beam X direction / 0 == no milling
"depth for drilling"              -> define the depth for drillings
"DM for drilling"                  -> diameter for drillings
"offset for drilling in X        -> offset value for startpoint of drillings in X direction
"offset for drilling in Y        -> offset value for startpoint of drillings in Y direction
"module for drilling in X    -> module for drillings in X direction
"module for drilling in Y    -> module for drillings in Y direction
"X offset for TSL"                -> offset value to move reference point of TSL in X direction
"Y offset for TSL"                -> offset value to move reference point of TSL in Y direction
"Z offset for TSL"                -> offset value to move reference point of TSL in Z direction
"number of drillings in X"  -> define number of drillings in X direction
"number of drillings in Y"  -> define number of drillings in Y direction
"TextHeight"                         -> define TextHeight for description
"TextColor"                           -> define TextColor for description

CHG  -  11.09.2006
#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit (1,"mm");

String sSide[] = {T("No"),T("Yes")};
PropString psSide ( 0, sSide, T("change side"));
PropString psText ( 1, T("metal part"), T("description"));

PropDouble pdSlotWidth( 0, U(100), T("width for slot"));
PropDouble pdSlotDepth( 1, U( 100), T("depth for slot"));
PropDouble pdSlotThick( 2, U(10), T("thickness for slot"));
PropDouble pdFMillWidth( 3, U(50),T("width for front mill"));
PropDouble pdFMillHeight( 4,U(100),T("height for front mill"));
PropDouble pdFMillDepth( 5, U(15), T("depth for front mill"));
PropDouble pdDrillDepth( 6, U(170),T("depth for drilling"));
PropDouble pdDrillDM ( 7, U(12),T("DM for drilling"));
PropDouble pdDrillX( 8, U(40), T("offset for drilling in X"));
PropDouble pdDrillY ( 9, U(40), T("offset for drilling in Y"));
PropDouble pdDrillModX ( 10, U(40), T("module for drilling in X"));
PropDouble pdDrillModY ( 11, U(40), T("module for drilling in Y"));

PropDouble pdTslVX( 12, U(0), T("X offset for TSL"));
PropDouble pdTslVY( 13, U(0), T("Y offset for TSL"));
PropDouble pdTslVZ( 14, U(0), T("Z offset for TSL"));

PropInt  pnNumDrillX( 0, 1, T("number of drillings in X"));
PropInt  pnNumDrillY( 1, 1, T("number of drillings in Y"));
PropInt pnTextHeight( 2, U(50), T("TextHeight"));
PropInt pnTextColor( 3, 4, T("Text Color"));

Vector3d vecBX = _X0;
Vector3d vecBY = _Y0;
Vector3d vecBZ = _Z0;
Point3d ptE = _Pt0 + vecBY*pdTslVY + vecBZ*pdTslVZ;
ptE.vis(8);
vecBX.vis(ptE,8);vecBY.vis(ptE,8);vecBZ.vis(ptE,8);

Point3d ptBCen = _Beam0.ptCen();
double ConLen = (ptBCen - ptE).length();
Vector3d vecXDir;

if (ConLen < 0 ){
	vecXDir = vecBX;}
else {
	vecXDir = -vecBX;}

vecXDir.vis(ptE,5);
Point3d ptBO,ptBU;
ptBO = ptE + vecBZ*(_H0/2);
ptBU = ptE - vecBZ*(_H0/2);
ptBO.vis(2);ptBU.vis(4);

if ( pdFMillDepth != U(0)) {
	House Ho1 (ptBO, vecBY, vecBZ, vecXDir, pdFMillWidth, pdFMillHeight, pdFMillDepth, 0, -1, 1, _kFemaleEnd, 0);
	_Beam0.addTool(Ho1);
}
Slot SL1 ( ptBO, vecXDir, vecBY, -vecBZ, pdSlotWidth, pdSlotThick, pdSlotDepth,1,0,1);
_Beam0.addTool(SL1);

int side = 1;
if (psSide == T("Yes") ){side = -1;}

Point3d ptDrillOrg = ptBO + vecXDir*pdDrillX - vecBZ*pdDrillY - vecBY*((_W0/2)*side);
Point3d ptLoop = ptDrillOrg;
for (  int i = 0; i < pnNumDrillX; i++){
	for ( int n = 0; n < pnNumDrillY; n++){
		Drill DrillLoop( ptLoop, ptLoop + vecBY*(pdDrillDepth*side), pdDrillDM/2);
		_Beam0.addTool( DrillLoop);
		ptLoop= ptLoop+ vecBZ*pdDrillModY;
	}
	ptDrillOrg = ptDrillOrg + vecXDir*pdDrillModX;
	ptLoop = ptDrillOrg;
}

Display dp1( pnTextColor);
dp1.textHeight( pnTextHeight);
dp1.draw( psText, ptBO + vecXDir*U(400), -vecXDir, vecBY, -1, 0); 
#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`'P`>`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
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
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!VYL8S3NQ\S&TA!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
&4`%``/_9
`

#End
