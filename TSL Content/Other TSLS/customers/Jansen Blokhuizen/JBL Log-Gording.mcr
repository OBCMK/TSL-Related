#Version 8
#BeginDescription
KR: 5-7-05: versie 1.1: added cutback of dovetail
KR: 30-6-05: versie 0.0: Removed some bugs.
EZ: 28-04-2009 Versie 1.2 Voor JBL Frezing in Logs verwijderd (Alleen gordingen worden ingefreesd)

Deze TSL alleen voor schuine daken toepassen



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
U(1,"mm");

PropDouble DiepteZ(1,U(7), "Diepte Zij");
PropDouble DiepteB(2,U(7), "Diepte Boven");
PropDouble DiepteO(3,U(7), "Diepte Onder");

String arYN[]={"No","Yes"};
PropString pSplit(0,arYN, "Split or Join balk");

PropDouble dDoveCutBack(4,U(20), "Dovetail cutback");

double dDepthDove=U(28);
double dXWidth=U(25);
double dYHeight=_Beam0.dD(_ZW)-U(20)-DiepteO;
double dAlfa=5; // angle in degrees

///////////////////////////////////////////////

if (_bOnInsert) {
  _Element.append(getElement());
  _Beam.append(getBeam());

  return;
}

if (_Element.length()==0) return;
ElementLog elLog = (ElementLog) _Element[0];
if (!elLog.bIsValid()) return;

assignToElementGroup(elLog, TRUE, 0, 'T');

if(!_Beam0.bIsValid()){
	eraseInstance();
	return;	
}

// find in Map if the _Beam0 was already split
int bHasSecond = FALSE;
if (_Map.getInt("bHasSecond") && (_Beam.length()>1) ) { // the second beam is the _Beam[1]
  bHasSecond =  _Beam[1].bIsValid() && _Beam[1].vecX().isParallelTo(_X0);
}

if (pSplit==arYN[1]) { // request to split
  pSplit.set(arYN[0]); // reset value to No

  if (!bHasSecond) { // can split 
    _Beam.append(Beam()); // so at least 2 entries now
    _Beam[_Beam.length()-1] = _Beam[1]; // move number 2 to end
    _Beam[1] = _Beam0.dbSplit(_Pt0,_Pt0); // add new number 2
    bHasSecond = TRUE;
  }
  else { // must join
    // if it has been split, then the _Beam[1] is valid
    _Beam0.dbJoin(_Beam[1]);
    _Beam[1] = Beam(); // reset number 2
    bHasSecond = FALSE;
  }
}


Beam bmSecond;
if (bHasSecond && (_Beam.length()>1)) { // the second beam is the _Beam[1]
  bmSecond = _Beam[1];
}
bHasSecond = bmSecond.bIsValid();
_Map.setInt("bHasSecond",bHasSecond); // reset the contents of _Map

// add dovetail
if (bHasSecond) {
    // altijd voor zorgen dat dove in zelfde richting staat
    Vector3d vecOffset = _X0;
    if (_X0.dotProduct(_XW+_YW)<0) vecOffset =-vecOffset;
 
    double dHH = _Beam0.dD(_ZW);
    Point3d ptOrg = _Pt0+0.5*dHH*_ZW - dDoveCutBack*vecOffset;
    Vector3d vecX = _ZW.crossProduct(vecOffset);
    Dove dv(ptOrg,vecX,_ZW,vecOffset , dXWidth,dYHeight, dDepthDove, dAlfa,_kMaleEnd);
    _Beam0.addTool(dv, _kStretchOnToolChange); // male beam
    dv.setEndType(_kFemaleEnd);
    bmSecond.addTool(dv,_kStretchOnToolChange); // is added with parameter : endtool active: will remove all other endtools during action
}

// coordsys of the element, determination of side, and repositioning of point
CoordSys csEl= elLog.coordSys(_Pt0);

Point3d ptMidLog = csEl.ptOrg()-elLog.dBeamWidth()/2*csEl.vecZ();
double Breedte = elLog.dBeamWidth();

Plane pl(ptMidLog,csEl.vecZ());
Beam arBmLog[0];
arBmLog=elLog.beam();


Beam arBm[0];
arBm.append(_Beam0);
if (bHasSecond) arBm.append(bmSecond);

for (int i =0; i<arBm.length() ; i=i+1) {

	Point3d ptCen = arBm[i].ptCen();
	Vector3d vecX = arBm[i].vecX();
	Vector3d vecZ = arBm[i].vecD(_ZW);
	Vector3d vecY = vecZ.crossProduct(vecX); vecY.normalize();
	double dH = arBm[i].dD(_ZW);
	double dW = (abs(vecZ.dotProduct(arBm[i].vecZ()))>0.5) ? arBm[i].dW() : arBm[i].dH();
	
	Line ln(ptCen,vecX);
	Point3d ptInter;
	if(pl.vecZ().isPerpendicularTo(ln.vecX())){
		eraseInstance();
		return;	
	}
	ptInter = ln.intersect(pl,0);	
	Point3d Pt0 = ptInter;
	_Pt0 = Pt0;
	
	Point3d pta = Pt0+vecY*dW/2;
	Point3d ptb = Pt0-vecY*dW/2;

	Point3d ptc = Pt0+vecZ*dH/2;
	Point3d ptd = Pt0-vecZ*dH/2;

	pta.visualize(1);
	ptb.visualize(1);

	ptc.visualize(2);
	ptd.visualize(2);


	BeamCut Bm1(pta, vecZ, vecX, vecY, dH*2, Breedte, DiepteZ*2);
	arBm[i].addTool (Bm1);
	BeamCut Bm2(ptb, vecZ, vecX, vecY, dH*2,Breedte,DiepteZ*2);
	arBm[i].addTool (Bm2);
	BeamCut Bm3(ptc, vecY, vecX, vecZ, dW*2,Breedte,DiepteB*2);
	arBm[i].addTool (Bm3);
	BeamCut Bm4(ptd, vecY, vecX, vecZ, dW*2,Breedte,DiepteO*2);
	arBm[i].addTool (Bm4);
	
	Point3d ptBCen = Pt0+vecZ*(DiepteO-DiepteB)/2;
	BeamCut Bm5(ptBCen,vecX, vecY, vecZ,1000, dW-DiepteZ*2,dH-DiepteO-DiepteB);
	Body bdBm5 = Bm5.cuttingBody();
	PlaneProfile ppBm5 = bdBm5.getSlice(Plane(_Pt0, _X0));
	Display dp(-1);
	dp.draw(ppBm5, _kDrawFilled);
	for (int j =0; j<arBmLog.length() ; j=j+1) {
          if (arBm.find(arBmLog[j])>=0) { // this log seems to be one of my 2 beams
		continue;
	    }

	   // arBmLog[j].addTool(Bm5);
	}
}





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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0!')*J>Y]!5*+948ME>25G]AZ"M%%(VC%(N5B<X4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`-=U098TTFQI-[%>2=FX7Y16B@EN;1@
MEN15984`7ZYSE"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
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
K`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`#_V0"@
`


#End
