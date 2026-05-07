#Version 8
#BeginDescription
Version 0.3 Will erase existing beam if manually inserted. hsbIds are 776, 777 and 778.
Version 0.2 Small elevation change
Version 0.1 Puts guard rails in opes































#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 3
#KeyWords 
#BeginContents
U(1,"inch");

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

Element el=_Element0;
if(!el.bIsValid()){
	eraseInstance();
}

CoordSys csEl=el.coordSys();
Vector3d vx=csEl.vecX();
Vector3d vy=csEl.vecY();
Vector3d vz=csEl.vecZ();
Point3d ptOrg=csEl.ptOrg();
_Pt0=ptOrg;
Beam arBmAll[]=el.beam();
Beam arBmHorizontal[]=vy.filterBeamsPerpendicularSort(arBmAll);
Beam arBmVertical[]=vx.filterBeamsPerpendicularSort(arBmAll);
Opening arOpAll[]=el.opening();

for(int o=0;o<arOpAll.length();o++){
	Opening op=arOpAll[o];
	CoordSys csOp=op.coordSys();
	Vector3d vxOp=csOp.vecX();
	Vector3d vyOp=csOp.vecY();
	Vector3d vzOp=csOp.vecZ();
	Point3d ptOrgOp=csOp.ptOrg();
	OpeningSF opSF=(OpeningSF)op;
	
	int bIsMedicalCab=FALSE;
	
	String str1;
	if(opSF.bIsValid()){
		str1=opSF.descrSF();
		ptOrgOp.transformBy(-el.vecY()*opSF.dGapBottom());
	}
	str1.makeUpper();

	String arStr2[]={"CAB","AP"};
	for(int s=0;s<arStr2.length();s++)
	{
		String str2=arStr2[s];
		
		if(str1.find(str2,0)>-1)
		{
			bIsMedicalCab=TRUE;
			break;	
		}
	}
	
	if(bIsMedicalCab)continue;
	
	PlaneProfile ppOpe(op.plShape());
	double dShrink=U(-1.5);
	double dOpeW=op.width();
	if(opSF.bIsValid()){
		dShrink-=opSF.dGapSide();
		dOpeW+=2*opSF.dGapSide();
	}
	ppOpe.shrink(dShrink);
	
	PLine arPlRing[]=ppOpe.allRings();
		
	PLine plOp=arPlRing[0];
	Body bdOp(plOp,el.vecZ()*U(40),0);
	double dDistBase=el.vecY().dotProduct(ptOrgOp-el.ptOrg());
	
	
	//make sure it needs it
	if(dDistBase >= U(40.25))continue;
	
	String strModName="none";
	int bIsDoor=dDistBase<=U(2)?TRUE:FALSE;
	int bIsDoubled=dOpeW>U(42.875)?TRUE:FALSE;
	int bIsDoubledMid=dOpeW>U(57.125)?TRUE:FALSE;

	for(int b=0;b<arBmAll.length();b++){
		if(arBmAll[b].realBody().hasIntersection(bdOp) && arBmAll[b].module().length()>1){
			strModName=arBmAll[b].module();
			break;
		}
	}
	if(strModName=="none"){
		reportMessage("\nTSL "+ scriptName()+" could not find an opening module name on wall " + el.number());
		continue;
	} 
	Point3d ptMidOp=csOp.ptOrg()+vxOp*op.width()/2;
	Body bdEdgeFind(ptMidOp+U(4)*vyOp-vxOp*U(200),ptMidOp+U(4)*vyOp+vxOp*U(200),U(4));
	bdEdgeFind.vis(5);
	Beam arBmMod[0];
	Beam arBmEdgePossible[0];
	Point3d arPtBms[0];

	for(int b=0;b<arBmAll.length();b++){
		if(arBmAll[b].hsbId()=="777" || arBmAll[b].hsbId()=="778" || arBmAll[b].hsbId()=="776"){
			arBmAll[b].dbErase();
			continue;
		}
		if(arBmAll[b].module()==strModName){
			arBmMod.append(arBmAll[b]);
			arPtBms.append(arBmAll[b].realBody().allVertices());
			if(arBmAll[b].realBody().hasIntersection(bdEdgeFind))arBmEdgePossible.append(arBmAll[b]);
		}
	}
	arPtBms=Line(el.ptOrg(),el.vecY()).orderPoints(arPtBms);
	
	
	
	
	Beam arBmV[]=vxOp.filterBeamsPerpendicularSort(arBmEdgePossible);
	Beam bmLeft,bmRight;
	Point3d arPtExtents[0];
	for(int b=1;b<arBmV.length();b++){
		double dd=vxOp.dotProduct(ptMidOp-arBmV[b].ptCen());
		if(vxOp.dotProduct(ptMidOp-arBmV[b].ptCen())<U(0)){
			bmLeft=arBmV[b-1];
			bmRight=arBmV[b];
			arPtExtents.append(bmLeft.realBody().extremeVertices(vxOp));
			arPtExtents.append(bmRight.realBody().extremeVertices(vxOp));
			break;
		}
	}
	
	if(arPtExtents.length()!=4){
		reportMessage("\nTSL "+ scriptName()+" could not find side studs for an opening on wall " + el.number());
		continue;
	}
	
	arPtExtents=Plane(el.ptOrg(),el.vecY()).projectPoints(arPtExtents);
	double dGuardL=abs(el.vecX().dotProduct(arPtExtents[1]-arPtExtents[2]));
	
	ptMidOp.setToAverage(arPtExtents);
	ptMidOp=ptMidOp.projectPoint(Plane(el.ptOrg()-el.dBeamWidth()*el.vecZ(),el.vecZ()),U(0));
	
	//Create Beams
	Beam bmNew;
	bmNew.dbCreate(ptMidOp,el.vecX(),el.vecZ(),el.vecY(),dGuardL,U(1.5),U(3.5),0,1,0);
	bmNew.setColor(bmLeft.color());
	bmNew.setModule(strModName);
	bmNew.assignToLayer(bmLeft.layerName());
	bmNew.setName("2x4");
	bmNew.setGrade("3");
	bmNew.setMaterial("SPF");
	bmNew.setHsbId("777");
	bmNew.setType(_kBrace);
	
	if(bIsDoor){
		Beam bm1=bmNew.dbCopy();
		bm1.setHsbId("776");
		Beam bm2=bmNew.dbCopy();
		
		bm1.transformBy(el.vecY()*U(3.25));
		bm2.transformBy(el.vecY()*U(21));
		
		if(bIsDoubledMid){
			Beam bm3=bm2.dbCopy();
			bm3.transformBy(el.vecZ()*U(1.5));
			bm3.setHsbId("778");
		}
	}
	bmNew.transformBy(el.vecY()*U(42));
	if(bIsDoubled){
		Beam bm=bmNew.dbCopy();
		bm.transformBy(el.vecZ()*U(1.5));
		bm.setHsbId("778");
	}
}

eraseInstance();
return;



#End
#BeginThumbnail



#End
