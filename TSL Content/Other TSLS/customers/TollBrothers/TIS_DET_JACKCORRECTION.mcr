#Version 8
#BeginDescription
Version 1.13 Takes Rough width of opening
Version 1.12 Ignors when no header is found
Version 1.11 Changed refference points for the edge of the opening
Version 1.1 Insert done per Element. Can be set in details.
RL; Select openings and it will insert the extra side beams when the Header is down. Created June 23 rd,2005.













#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 13
#KeyWords 
#BeginContents
Unit(1,"inch");

String arHsbIdHeader[] = {"78","71","77","70"};

	
// bOnInsert
if (_bOnInsert){

	PrEntity ssE("\nSelect a set of elements",Element());
			if (ssE.go())
			{
				Entity ents[0]; 
				ents = ssE.set(); 
				// turn the selected set into an array of elements
				for (int i=0; i<ents.length(); i++)
				{
					if (ents[i].bIsKindOf(Wall()))
					{
						_Element.append((Element) ents[i]);
					}
				}
			}
	
	//PREPARE TO CLONING
	// declare tsl props 
	TslInst tsl;
	String sScriptName = scriptName();

	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Beam lstBeams[0];
	Entity lstEnts[1];
	Point3d lstPoints[1];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
		
	for(int i=0; i<_Element.length();i++){
		lstEnts[0] = _Element[i];
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString );
	}
	eraseInstance();
	return;	
	
}//END if (_bOnInsert)

Element el=_Element[0];
Opening arOpe[]= el.opening();

//Check if there is an element selected.
if(arOpe.length()==0){eraseInstance();return;}

for (int iOpe=0;iOpe<arOpe.length();iOpe++){
	//Assign selected element to el.
	Opening op = arOpe[iOpe];
	OpeningSF opSF=(OpeningSF)op;
	_Pt0 = op.coordSys().ptOrg();
	double dOpW=op.width();

	Element el = op.element();
	if (!el.bIsValid()) {
		reportMessage("\nNo valid element found.");
		return;
	}

	int nOffLeft=1,nOffRight=1;
	double dGS=0;
	if(opSF.bIsValid()){
		nOffLeft=opSF.numBeamsSupport();
		nOffRight=opSF.numBeamsSupportRight();
		dGS=opSF.dGapSide();
		dOpW=opSF.widthRough();
	}

	PLine pl = op.plShape();
	CoordSys csOp=op.coordSys();
	Point3d pts = csOp.ptOrg()- (U(1.5)*nOffLeft + dGS+U(1.5))*csOp.vecX();//pl.ptStart();pts.vis(1);
	Point3d ptm = csOp.ptOrg()+ (U(1.5)*nOffLeft + dGS + dOpW+U(1.5))*csOp.vecX();//pl.ptMid();ptm.vis(1);
	Beam arBm[0];

	Beam arBmA[] = el.beam();
	for (int a=0; a<arBmA.length(); a++) {
		double dd1 = el.vecX().dotProduct(arBmA[a].ptCen()-pts);
		double dd2 = el.vecX().dotProduct(arBmA[a].ptCen()-ptm);
		if(dd1*dd2<0){
			arBm.append(arBmA[a]);
		}
	}
	Beam arBmHeader[0];
	Beam arBmJack[0];
	for (int b=0; b<arBm.length(); b++) {
		Beam bm = arBm[b];
		if ( arHsbIdHeader.find(bm.hsbId()) != -1) {
			arBmHeader.append(bm);
		}
		if (bm.hsbId()=="214"){
			arBmJack.append(bm);
		}
		if (bm.hsbId()=="68"||bm.hsbId()=="66"||bm.hsbId()=="69"||bm.hsbId()=="67"){
			bm.dbErase();
		}
	}
	if (arBmJack.length()==0 || arBmHeader.length()==0 )continue;

	Beam bmH = arBmHeader[0];
	Point3d pt1=bmH.ptCen()-bmH.vecX()*(bmH.dL()*0.5)+U(0.75)*bmH.vecX();
	Point3d pt2=bmH.ptCen()+bmH.vecX()*bmH.dL()*0.5-U(0.75)*bmH.vecX();

	if(arBmJack.length()>0){
		Beam bm = arBmJack[0];
		double d1 = el.vecX().dotProduct(pt1-bm.ptCen());
		double d2 = el.vecX().dotProduct(pt2-bm.ptCen());
		Vector3d v1(pt1-bmH.ptCen());
		Vector3d v2(pt2-bmH.ptCen());
		Beam bm1 = bm.dbCopy();
		Beam bm2 = bm.dbCopy();
		bm1.transformBy(d1*el.vecX());
		bm1.setHsbId("68");
		bm2.transformBy(d2*el.vecX());
		bm2.setHsbId("69");
	}
}
eraseInstance();












#End
#BeginThumbnail










#End
