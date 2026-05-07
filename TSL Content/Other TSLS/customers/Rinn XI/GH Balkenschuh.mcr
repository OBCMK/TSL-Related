#Version 6
#BeginDescription
# Version: 1.1    Datum: 07.11.03   Author: TH
erzeugt GH-Balkenschuhe  inkl. einer optionalen Markierung am Haupttr‰ger












#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#BeginContents
_X0.visualize(_Pt0,1);
_Y0.visualize(_Pt0,3);
_Z0.visualize(_Pt0,150);
U(1,"mm");
PropDouble RS(0,U(0,"mm"),T("L‰ngentoleranz"));
PropDouble dBlattH(1,0,T("Ausblattung"));

String MarkList[]={T("Riﬂ"),T("Riﬂ mit Bezeichnung"),T("Riﬂ mit Stabnummer"),T("keine")};
PropString Markierung(2,MarkList,T("Markierung"));
String sP3[]={T("1-seitig"),T("2-seitig")};
PropString sSeiten(3,sP3,T("Anschluﬂ"));
String sP4[] = {T("Ja"),T("Nein")};
PropString sManuell(4,sP4,T("Auswahl manuell"),1);

int nArtNr[] = {40501, 40502, 40503, 40504, 40505, 40506, 40507, 40508, 40509, 40510, 40511, 40512, 40517, 40518, 40519, 40520, 40521, 40522, 40523, 40524, 40525};
int nAnzNail[] = {76, 88, 94, 100, 76, 88, 94, 100, 76, 88, 94, 100, 60, 76, 88, 100, 60, 90, 76, 88, 76};
double dBbs[] = {U(100), U(100), U(100), U(100), U(120), U(120), U(120), U(120), U(140), U(140), U(140), U(140), U(160), U(160), U(160), U(160), U(180), U(180), U(180), U(180), U(200)};
double dHbs[] ={U(240), U(280), U(300), U(320), U(240), U(280), U(300), U(320), U(240), U(280), U(300), U(320), U(200), U(240), U(280), U(320), U(200), U(220), U(240), U(280), U(240)};
double dAbs[] ={U(182), U(182), U(182), U(182), U(202), U(202), U(202), U(202), U(222), U(222), U(222), U(222), U(242), U(242), U(242), U(242), U(262), U(262), U(262), U(262), U(282)};
double dH_Nbs[] = {U(222), U(262), U(282), U(302), U(222), U(262), U(282), U(302), U(222), U(262), U(282), U(302), U(182), U(222), U(262), U(302), U(182), U(202), U(222), U(262), U(222)};
double dHNmin[] = {U(242), U(282), U(302), U(322), U(242), U(282), U(302), U(322), U(242), U(282), U(302), U(322), U(202), U(242), U(282), U(322), U(202), U(222), U(242), U(282), U(242)};
double dHNmax[] = {U(360), U(420), U(450), U(480), U(360), U(420), U(450), U(480), U(360), U(420), U(450), U(480), U(300), U(360), U(420), U(480), U(300), U(330), U(360), U(420), U(360)};
double dBH1s[] = {U(100), U(100), U(100), U(100), U(120), U(120), U(120), U(120), U(140), U(140), U(140), U(140), U(160), U(160), U(160), U(160), U(180), U(180), U(180), U(180), U(200)};
double dBH2s[] ={U(100), U(100), U(100), U(100), U(100), U(100), U(100), U(100), U(100), U(100), U(100), U(100), U(120), U(120), U(120), U(120), U(120), U(120), U(120), U(120), U(120)};
double dNailD[] = {U(4), U(4), U(4), U(4), U(4), U(4), U(4), U(4), U(4), U(4), U(4), U(4), U(4), U(4), U(4), U(4), U(4), U(4), U(4), U(4), U(4)};
double dNailL[] ={U(50), U(50), U(50), U(50), U(60), U(60), U(60), U(60), U(60), U(60), U(60), U(60), U(60), U(60), U(60), U(60), U(70), U(70), U(70), U(70), U(70)};
double dTiefe[] = {U(56), U(56), U(56), U(56), U(56), U(56), U(56), U(56), U(56), U(56), U(56), U(56), U(56), U(56), U(56), U(56), U(56), U(56), U(56), U(56), U(56)};
double dBlechD[] = {U(2), U(2), U(2), U(2), U(2), U(2), U(2), U(2), U(2.5), U(2.5), U(2.5), U(2.5), U(2.5), U(2.5), U(2.5), U(2.5), U(2.5), U(2.5), U(2.5), U(2.5), U(2.5)};
//set beam dims
double dHN, dBN, dHH, dBH;
dHN = _Beam0.dD(_Z0);
dBN = _Beam0.dD(_Y0);
dHH = _Beam1.dH();
dBH = _Beam1.dW();

//find valid types
int nValidArt[0];
for ( int i = 0; i < nArtNr.length(); i++) {
	if (dBN == dBbs[i] &&
	   dHN >= dHNmin[i] &&  
	   dHN <= dHNmax[i]) {
		if(sSeiten == T("1-seitig")){
			if(dBH >= dBH1s[i])
				nValidArt.append(nArtNr[i]);
		}	
		else
			if(dBH >= dBH2s[i]) nValidArt.append(nArtNr[i]);
		
	}
	else if (dBN < dBbs[i])
		break;
}// end i

if (sManuell == T("Ja")) nValidArt = nArtNr;

//define cut
Cut endcut (_Pt0- (RS)*_X0, _X0);
_Beam0.addTool(endcut,1);


if (nValidArt.length()<=0) {
	reportNotice("\n" + T("Der Bauteilquerschnitt ist f¸r keinen Balkenschuh dieser Serie geeignet."));
	Display dpGeneral(1);
	Body bd0 (_Pt0, _Pt0 + _ZW * U(1),U(100));
	Body bd1 (_Pt0, _Pt0 + _ZW * U(1),U(80));
	bd0.subPart(bd1);
	dpGeneral.draw(bd0);
	return;
}

PropInt nGHNr(0,nValidArt,T("Artikel-Nr."),0);

//change prop if not a valid one
int nInList = FALSE;
for (int j=0;j<nValidArt.length();j++)
	if (nGHNr == nValidArt[j]) nInList = TRUE;
if ( nInList == FALSE) nGHNr.set(nValidArt[0]);

//find selected type
int nFound=0;
for (int i=0;i<nArtNr.length();i++)
   if(nArtNr[i]==nGHNr) nFound=i;

//add tool if desired
if (dBlattH>0) {
	BeamCut bc0(_Pt0 -  _Z0 * 0.5 * dHN , _X0,_Y0,_Z0, U(50) + U(1), dBN, dBlattH,-1,0,1);
	_Beam0.addTool(bc0);
}

Point3d p0;
p0 = _Pt0 - _Z0 * (0.5 * dHN - dBlattH + dBlechD[nFound]);
p0.vis(2);
MetalPart mp1(p0, _X0,_Y0,_Z0, U(50), dBbs[nFound] + 2 * dBlechD[nFound], dBlechD[nFound],-1,0,1);
MetalPart mp2(p0 + 0.5 * dBbs[nFound] * _Y0, _X0,_Y0,_Z0, U(50), dBlechD[nFound], dHbs[nFound],-1,1,1);
MetalPart mp3(p0 - 0.5 * dBbs[nFound] * _Y0, _X0,_Y0,_Z0, U(50), dBlechD[nFound], dHbs[nFound] ,-1,-1,1);
MetalPart mp4(p0 - 0.5 * dBbs[nFound] * _Y0 , _X0,_Y0,_Z0, dBlechD[nFound], 0.5 * (dAbs[nFound] - dBN), dHbs[nFound] ,-1,-1,1);
MetalPart mp5(p0 + 0.5 * dBbs[nFound] * _Y0, _X0,_Y0,_Z0, dBlechD[nFound], 0.5 * (dAbs[nFound] - dBN), dHbs[nFound] ,-1,1,1);


String sType = "GH05-" + dBbs[nFound] + "/" + dHbs[nFound];
String ModelBez ="GH05 Nr." + nArtNr[nFound];
model(sType);
dxaout("HSBDESC2",T("Balkenschuh") + " " + ModelBez);//Bezeichnung
material(T("Stahl, verzinkt"));



Hardware( T("Nagel"), T("Rillenn‰gel"), T("Rillennagel") +  " " + dNailD[nFound] + " x " + dNailL[nFound], dNailL[nFound], dNailD[nFound], nAnzNail[nFound], T("verzinkt"), "");


Display dpModel(8);
dpModel.textHeight(U(5));
dpModel.draw(sType, p0 - _X0 * U(25), -_Y0, _X0, 0, 0);


//Markierung
Point3d pt1 = Line(_Pt0 - _Y0 * 0.5 * dBN,_X0).intersect(_Plf,0);
Point3d pt2 = Line(_Pt0 + _Y0 * 0.5 * dBN,_X0).intersect(_Plf,0);
Mark mrk; // default constructor
if (Markierung=="Riﬂ")
    mrk = Mark(pt1,pt2,-_Z1);
else if (Markierung==T("Riﬂ mit Bezeichnung"))
    mrk = Mark(pt1,pt2,-_Z1, ModelBez);
else if (Markierung==T("Riﬂ mit Stabnummer"))
    mrk = Mark(pt1,pt2,-_Z1,0); // 0 is index of _Beam0
_Beam1.addTool(mrk);


setCompareKey(ModelBez + sType);
// (c) 04.09.2003 Thorsten Huck hsb-SYSSTEMS gmbh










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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P""F9A0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`.0989J)[&E/<FK(V"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"O70<H4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`#XA\U9S-:9+69J%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%>N@Y0H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`)(AR36<S:GL25F:!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
E`"@`H`*`"@`H`*`"@`H`*`"@!1UH$QU`@H`*`"@`H`*`"@#_V4R1
`

#End
