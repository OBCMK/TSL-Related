#Version 7
#BeginDescription
Makro for Janebo

to be used:
select first beam
select second beam

INFO: CHG - 1.10.2003
          : CHG - 21.01.2005 - changed
#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
//ti = tiefe; be = breite ; la = länge,ho = höhe; dm = durchmesser; zu = zusatz
//bo = bohrung;sl = schlitz ; fa = fräse; st = stahlteil
//sp = sprungmaß;ab = abstand; ve = versatz
//kombinationen der definitionen ergibt die variable
int inx,anz;
double slbe,slti,slho;
double fabe, fati,faho,fave,fazube;
double boho,bola,bodm,boab,bosp,bosp1,boabti,bove;
double bohkdm,bohkabo,bohkabv;
double stti,stbe,stho,stzuti,stzuho,stsp,stbe1;
double ho(3,0,"offset Z direction");
String be[] = { "Yes","No"};String be1; String jan[] = {"H 180","H 170"};String jan1[] = {"H 300","H 320"};
PropString BeS(1,be,"offset depth");


if (_H0 >159){
stti = 225;
stbe1 = 90;
stsp = 40; stzuti = 10 ; stzuho = 20;
boabti = 200;

if (_H0 <199){
	stho = _H0; anz = 2; boab = 60;boho = 49;be1 = "H 140"; 
	bosp1 = 60;bove = 12;faho = 150;
	bohkdm = 12;bohkabo = 135;bohkabv = 60;
	}

if   ((_H0 >199)&&(_H0 < 259)){
	PropString jane (5,jan,"Janebo_Typ");
	if (jane == "H 180"){
		 stho = _H0; anz = 3; boab = 60;boho = 45; be1 = "H 180";
		bosp1 = 55;bove = 12;faho = 190;
		bohkdm = 12;bohkabo = 135;bohkabv = 60;
	}
	else{
		 stho = _H0; anz = 4; boab = 0;boho = 25; be1 = "H 170";
		 bosp1 = 40;bove =0;fazube = -30;stbe1 = 60;
		 boabti = 90;stti = 115;faho = 190;
		 bohkdm = 12;bohkabo = 100;bohkabv = 40;
	}
}
else if ((_H0 >259) &&  (_H0 < 290)){
	stho = _H0; anz = 4; boab = 60;boho = 49;be1 = "H 260"; 
	bosp1 = 60;bove = 12;faho = 270;
	bohkdm = 12;bohkabo = 135;bohkabv = 60;
}
else if (_H0 >291){
	PropString jane(5,jan1,"Janebo_Typ");
	if (jane == "H 300"){
		stho = _H0; anz = 5; boab = 60;boho = 49;be1 = "H 300"; 
		bosp1 = 55;bove = 12;stti = 215;faho = 290;
		bohkdm = 12;bohkabo = 125;bohkabv = 60;
	}
	else if (jane == "H 320"){
		stho = _H0;anz = 5; boab = 60;boho = 49; be1 = "H 320";
		bosp1 = 60;bove = 12;faho = 310;
		bohkdm = 12;bohkabo = 135;bohkabv = 60;
	}
}


if (BeS == "Yes"){
	stbe = 90 + fazube ;fati = 15;fave =15;
}
else{
	stbe = 100 + fazube;fati = 20;fave = 0;
}

slbe = 12; slti = stti + stzuti - fave; slho = stho +stzuho  - ho;
fabe = stbe ;
bola = _W0 - 25 ; bodm = 12; bosp = 0;
/*
_X1.visualize(_Pt0,3);
_Y1.visualize(_Pt0,3);
_Z1.visualize(_Pt0,3);
*/
_X0.visualize(_Pt0,3);
_Y0.visualize(_Pt0,3);
_Z0.visualize(_Pt0,3);

Point3d eso,esb;

eso = _Pt0 + _Z0*((_H0/2)+stzuho);
esb = eso - _X0*(boabti-fave) - _Z0*stzuho;
eso.vis(8);esb.vis(8);

//eso.visualize(120);esb.visualize(120);

if (BeS == "Yes"){
	Cut c1 ( _Pt0, _X0);
	_Beam0.addTool(c1,1);

	House mo1(eso,_Y0,_Z0,_X0,fabe,faho,fati,0,-1,1,1);
	_Beam1.addTool(mo1);
}
else{
	House mo1(eso,_Y0,_Z0,-_X0,fabe,faho,fati,0,-1,1,1,_kFemaleEnd);
	_Beam0.addTool(mo1);
	Cut c1 ( _Pt0, _X0);
	_Beam0.addTool(c1,1);

}
Slot sl1(eso , _X0,_Y0,-_Z0,slti,slbe,slho,-1,0,1);
_Beam0.addTool(sl1);

Vector3d vecY1;
String Se[]={"left","right"};
PropString oSe(0,Se,"side for drillings");

if (oSe == "left"){
	vecY1 = -_Y0;
	}
else {
	vecY1 = _Y0;
}

Point3d bost , boen,bost1,boen1;
Drill d1;

for (inx = 0; (inx < anz);inx++) { 
	bost = esb  - vecY1*(_W0/2) - _Z0*(boho+bosp-ho);
	boen = bost + vecY1*bola;
	d1 = Drill (bost,boen,bodm/2);
	_Beam0.addTool(d1);

	if (boab >0){
		bost1 = bost + _X0*boab  - _Z0*bove;
		boen1 = bost1 + vecY1*bola;
		d1 = Drill (bost1,boen1,bodm/2);
		_Beam0.addTool(d1);
	}	
	bosp = bosp +bosp1;
}
Point3d ehko, bohkst,bohken;

ehko = _Pt0 + _X0*fave - vecY1*(_W0/2) + _Z0*(_H0/2);
bohkst = ehko - _X0*bohkabv  - _Z0*bohkabo;
bohken = bohkst + vecY1*bola;

d1 = Drill(bohkst,bohken,bohkdm/2);
_Beam0.addTool(d1);

Point3d maein,maein2;
Mark ma1;
if (BeS == "No"){
	maein = _Pt0 - _Y0*(stbe1/2) + _Z0*(_H0/2);
	maein.vis(8);
	ma1 = Mark(maein, _Z0);
	_Beam1.addTool(ma1);
	ma1 = Mark(maein + _Y0*stbe1,_Z0);
	_Beam1.addTool(ma1);
}

}

Display dp1(8);
dp1.textHeight(50);
dp1.dimStyle("HSB25");
dp1.showInDxa(TRUE);
Point3d txpt = _Pt0+_Z0*(_H0/2) + _X0*U(-300) + _Y0*U(25);
dp1.draw(be1,txpt,-_X0,-_Y0,1,1);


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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"S0`U/N@>G%)%2WN.IDA0`
M4`%`!0`4`%`!0`4`%`"$`]10-.PG*]?F'ZTAZ,4$$9!R*9.PM`!0`4`%`!0`
M4`%`!0`4`%`#6X*GWQ_G\<4BEU7]?U:XZF2%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`#1PY'KS2*>PZF2%`!0`4`%`!0`4`%`!0`4`%`!0`T
MKSD'!H'<`><$8-`6[#J!!0`4`%`!0`4`%`!0`4`-894XZ]J!K<4'(R.AH%L+
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`UN&4_A2*6S'4R0H`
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
K4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%``#_V10`
`




#End
