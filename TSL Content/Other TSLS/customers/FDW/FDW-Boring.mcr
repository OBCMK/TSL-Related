#Version 8
#BeginDescription











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm");
PropDouble Hoogte(1,2160, "Hoogte Boven");
PropDouble HoogteOnder(2,0, "Hoogte Onder");
PropDouble DieptePot(3,38,"Diepte Pot");

String NaamStr[] = {"Electra" ,"Electra Pot voor" ,"Electra Pot achter" ,"Electra Pot voor en achter", "Buis"} ;

PropString Naam	(0, NaamStr, "Naam", 0);

if (_bOnInsert) {
  _Element.append(getElement());
  _Pt0 = getPoint("Positie");
  return;
}

double Diepte=0;
 

// check execute conditions
if (_Element.length()==0) return;
ElementLog elLog = (ElementLog) _Element[0];
if (!elLog.bIsValid()) return;

// coordsys of the element, determination of side, and repositioning of point
CoordSys csEl= elLog.coordSys(_Pt0);


double dx = csEl.vecX().dotProduct( _Pt0 - csEl.ptOrg());
Point3d pta = csEl.ptOrg() + csEl.vecX()*dx - csEl.vecZ()*(elLog.dBeamWidth()/2+Diepte)+ csEl.vecY()*HoogteOnder;
Point3d ptb = pta + csEl.vecY()*(Hoogte-HoogteOnder);
Point3d ptbVoor = ptb+csEl.vecZ()*elLog.dBeamWidth();
Point3d ptbVoorIn = ptb+csEl.vecZ()*elLog.dBeamWidth()/2-csEl.vecZ()*DieptePot;

Point3d ptbAchter = ptb-csEl.vecZ()*elLog.dBeamWidth();
Point3d ptbAchterIn = ptb-csEl.vecZ()*elLog.dBeamWidth()/2+csEl.vecZ()*DieptePot;

Beam arBm[ ]= elLog.beam();


Drill DrBoring (pta,ptb,18);

for (int i =0; i<arBm.length() ; i=i+1) {
	arBm[i].addTool(DrBoring );		
}

Display dp(1);

if(Naam=="Buis"){
	Body BdBuis(pta,ptb,18);	
	dp.draw(BdBuis);
}	
else {
	dp.color(3);
	PLine PlElectra (pta,ptb);	
	dp.draw(PlElectra );
	
	if(Naam=="Electra Pot voor"){
		Drill DrElectra (ptbVoorIn,ptbVoor,34);
		for (int i =0; i<arBm.length() ; i=i+1) {
			arBm[i].addTool(DrElectra );		
		}
		
      }	
	if(Naam=="Electra Pot achter"){
		Drill DrElectra (ptbAchterIn,ptbAchter,34);
		for (int i =0; i<arBm.length() ; i=i+1) {
			arBm[i].addTool(DrElectra );		
		}
		
      }	

	if(Naam=="Electra Pot voor en achter"){
		Drill DrElectra (ptbVoor,ptbAchter,34);
		for (int i =0; i<arBm.length() ; i=i+1) {
			arBm[i].addTool(DrElectra );		
		}
		
      }	
}














#End
#BeginThumbnail







#End
