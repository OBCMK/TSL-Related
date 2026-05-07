#Version 8
#BeginDescription
Makes a milling around a beam.
Select the element and then the beam.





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
//
//KR: 30-6-05: versie 0.0: Removed some bugs.
//KR: 5-7-05: versie 1.1: added cutback of dovetail
//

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
	
	for (int j =0; j<arBmLog.length() ; j=j+1) {
          if (arBm.find(arBmLog[j])>=0) { // this log seems to be one of my 2 beams
		continue;
	    }
	    arBmLog[j].addTool(Bm5);
	}	

}





#End
#BeginThumbnail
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
MO_)SY?VNX>79G&<;B<9P.GH*SZ*Q;;W.F,5'1*P4444B@HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`/:M7^)/A+37DBTY=1UIPZA9%`LXBI7)(+!W)!P,%%[\],
M\OJ'Q@UZ2X5M'M-.TB*.5GC$=NL\F"1MW/,&Y7'50HR2<>GGM%7*K.6[,88>
ME#X8ES4M6U+6;A;C5-0N[Z=4"+)=3-*P7).`6).,DG'N:IT45!L%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
G!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`'__9
`

#End
