#Version 7
#BeginDescription
Improved
KR: 30-6-05: Initial version.








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
U(1,"mm");


String TypeStr[] = {"Doorlopend" ,"Rakend" } ;

PropString Type	(0, TypeStr, "Type", 0);

PropDouble DiepteZL(1,U(6), "Diepte Zij links");
PropDouble DiepteZR(2,U(6), "Diepte Zij rechts");

PropDouble DiepteO(3,U(5), "Diepte Onder");

PropDouble Speling(4,U(1), "Speling");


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

// coordsys of the element, determination of side, and repositioning of point
CoordSys csEl= elLog.coordSys(_Pt0);

Point3d ptMidLog = csEl.ptOrg()-elLog.dBeamWidth()/2*csEl.vecZ();
double Breedte = elLog.dBeamWidth();

Plane pl(ptMidLog,csEl.vecZ());
Beam arBmLog[0];
arBmLog=elLog.beam();

Beam arBm[0];
arBm.append(_Beam0);


for (int i =0; i<arBm.length() ; i=i+1) {

	Vector3d vecX = arBm[i].vecX();
	Vector3d vecZ = arBm[i].vecD(_ZW);
	Vector3d vecY = vecZ.crossProduct(vecX); vecY.normalize();

	
	Point3d ptCen = arBm[i].ptCen()+vecY*(DiepteZR-DiepteZL)/2;
	vecY.vis(ptCen,2);
	double dH = arBm[i].dD(_ZW);
	double dW = (abs(vecZ.dotProduct(arBm[i].vecZ()))>0.5) ? arBm[i].dW() : arBm[i].dH();
	double dL=arBm[i].dL();

	Point3d ptCen2 = arBm[i].ptCen();
	
	Line ln(ptCen2,vecX);
	if(pl.vecZ().isPerpendicularTo(ln.vecX())){
		eraseInstance();
		return;	
	}
	Point3d ptInter = ln.intersect(pl,0);	
	Point3d Pt0 = ptInter;
	_Pt0 = Pt0;
	Pt0.vis();
	
	// calculate top point of bottom freez
	Line lnBelow(ptCen-0.5*dH*vecZ, vecX);
	Point3d ptBelowUp = lnBelow.intersect(pl,0.5*Breedte);	
	Point3d ptBelowDown = lnBelow.intersect(pl,-0.5*Breedte);	
	Vector3d vecBelow = ptBelowUp - ptBelowDown;
	Point3d ptTop=ptCen+0.5*dH*vecZ;
	ptTop.vis();
ptBelowUp.vis();
ptBelowDown.vis();
	Point3d ptBelow = ptBelowDown + 0.5*vecBelow;
	ptBelow += 0.5*abs(_ZW.dotProduct(vecBelow))*_ZW;
	ptBelow += DiepteO*_ZW;
	ptBelow.vis();
	
	// beamcut on _Beam0, at the bottom
	BeamCut BcBelow(ptBelow, vecY, csEl.vecZ(), _ZW, dW*2,Breedte,U(1000), 0,0,-1);
	arBm[i].addTool (BcBelow);
	
	// calculate beamcuts on the side
	Point3d pta = Pt0+vecY*(dW/2)-vecY*Speling	;
	Point3d ptb = Pt0-vecY*dW/2+vecY*Speling;
	
	pta.vis();
	
	//pta.visualize(1);
	//ptb.visualize(1);
	BeamCut Bm1(pta, _ZW, csEl.vecZ(), vecY, dH*2, Breedte, DiepteZL*2);
	arBm[i].addTool (Bm1);
	BeamCut Bm2(ptb, _ZW, csEl.vecZ(), vecY, dH*2,Breedte,DiepteZR*2);
	arBm[i].addTool (Bm2);

	double BeamCutH = dH*0.75;
	
	if (Type== "Doorlopend"){
		BeamCutH = 1000	;
	}
	
	// beamcut in logs
	BeamCut BcLogs(ptBelow, csEl.vecZ(), vecY, _ZW , Breedte*2, dW-(DiepteZL+DiepteZR), BeamCutH , 0,0,1);
	BeamCut BcLogsTop(ptTop,vecX,vecY,vecZ, dL, dW-(DiepteZL+DiepteZR), dH*.75, 0,0,-1);

		
	for (int j =0; j<arBmLog.length() ; j=j+1) {
          if (arBm.find(arBmLog[j])>=0) { // this log seems to be one of my 2 beams
		continue;
	    }
	    arBmLog[j].addTool(BcLogs);
	    if (Type== "Rakend"){	    
	    	arBmLog[j].addTool(BcLogsTop);
          }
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
M!0`4`%`!0`4`%`!0`4`%`!0`UV"*6/04#2N[%)W+N6-0SIBK*PE(84`%`!0`
M4`%`!0`4`%`#6;`IB;L14S(*8!0`4`%`!0`4`%`!0`4`%`!0!;LX<GS&[=!0
MA2=M"Y3,PH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`IS2^8W'
MW1TJ&[G1"/*B.D6%`!0`4`%`!0`4`%`!0`A.!F@3T(B<G-49-W$I@%`!0`4`
M%`!0`4`%`!0`4`%`$UM#YKY/W1UH$W;4T`,#`IF8M`!0`4`%`!0`4`%`!0`4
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
B2&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`#_V:YC
`





#End
