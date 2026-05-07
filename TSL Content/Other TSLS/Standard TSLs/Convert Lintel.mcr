#Version 8
#BeginDescription
CS:Ver1.0: 17/02/2010 Ver1.0-Converts single lintel to multiple beams for SIP panels (Beam must have Lintel name)
CS:Ver1.1: 03/12/2010 Ver1.1-Bugfix for existing beam to change its name and material, set all beams to Header types











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
Unit (1,"mm");

PropString sName1(0,"","Enter Name of 1st Beam");
PropString sMaterial1(1,"","Enter Material of 1st Beam");
PropDouble dWidth1(0,0,"Enter Width of 1st Beam");

PropString sName2(2,"","Enter Name of 2nd Beam");
PropString sMaterial2(3,"","Enter Material of 2nd Beam");
PropDouble dWidth2(1,0,"Enter Width of 2nd Beam");

PropString sName3(4,"","Enter Name of 3rd Beam");
PropString sMaterial3(5,"","Enter Material of 3rd Beam");
PropDouble dWidth3(2,0,"Enter Width of 3rd Beam");

PropString sName4(6,"","Enter Name of 4th Beam");
PropString sMaterial4(7,"","Enter Material of 4th Beam");
PropDouble dWidth4(3,0,"Enter Width of 4th Beam");

PropString sName5(8,"","Enter Name of 5th Beam");
PropString sMaterial5(9,"","Enter Material of 5th Beam");
PropDouble dWidth5(4,0,"Enter Width of 5th Beam");




if (_bOnDbCreated) {
	setPropValuesFromCatalog(_kExecuteKey);
}

if (_bOnInsert) {
//  showDialog();
//Select all beams
	PrEntity ssE("\nSelect a set of beams",Beam());
	
		if (ssE.go()) { 
		Entity ents[0];
    		ents = ssE.set(); 
    		for (int i=0; i<ents.length(); i++) { 
			 Beam el = (Beam)ents[i];   
			if (el.bIsValid()) { 
			 _Beam.append(el);  
			}
		}
	}
	if (_kExecuteKey=="") {showDialog();}
return; 
}

Beam bmLintels[0];
for(int i=0;i<_Beam.length();i++)
{
	Beam bmCurr=_Beam[i];
	String sBmName=bmCurr.name();
	if(sBmName=="Lintel")
	{
		bmLintels.append(bmCurr);
	}
}
//Put Prop Beams in array
String sBmNames[]={sName1,sName2,sName3,sName4,sName5};
String sBmMaterials[]={sMaterial1,sMaterial2,sMaterial3,sMaterial4,sMaterial5};
double dBmWidths[]={dWidth1,dWidth2,dWidth3,dWidth4,dWidth5};
//Check if the total width of the Lintel is equal to the original entity
double dTotalPropW=dWidth1+dWidth2+dWidth3+dWidth4+dWidth5;
for(int i=0;i<bmLintels.length();i++)
{
	Beam bmCurr=bmLintels[i];
	Point3d ptBmCen=bmCurr.ptCen();
	String sCurrID=bmCurr.hsbId();
	if(sCurrID=="")
	{
		sCurrID=-1;
	}
	double dBmCurrDepth=bmCurr.dH();
	double dBmCurrWidth=bmCurr.dW();
	double dBmCurrLenth=bmCurr.dL();
	Vector3d bmVecX=bmCurr.vecX();
	Vector3d bmVecY=bmCurr.vecY();
	Vector3d bmVecZ=bmCurr.vecZ();		
	int nBmColor=bmCurr.color();
	if(dTotalPropW==dBmCurrWidth)
	{
		//Find Point on Side Face of beam at the centre
		Body bdBmCurr=bmCurr.realBody();
		Line lnVecY(ptBmCen,bmVecY);
		bdBmCurr.vis();
		//lnVecY.vis();
		Point3d ptBmSideIntersect[]=bdBmCurr.intersectPoints(lnVecY);
		Point3d ptSideOfVecY;
		//Check Direction of Points
		for(int j=0;j<ptBmSideIntersect.length();j++)
		{
			Point3d ptCurr=ptBmSideIntersect[j];
			Vector3d vecCenSide=ptCurr-ptBmCen;
			//vecCenSide.vis(ptBmCen,3);
			double dp=vecCenSide.dotProduct(bmVecY);
			if(dp>0)
			{
				ptSideOfVecY=ptCurr;
			}
			//ptBmSideIntersect[j].vis();
		}
		ptSideOfVecY.vis();
		Point3d ptBmNewCen=ptSideOfVecY;
		for(int j=0;j<sBmNames.length();j++)
		{
			String sCurrName=sBmNames[j];
			String sCurrMaterial=sBmMaterials[j];
			double dCurrWidth=dBmWidths[j];
			if(dCurrWidth==0){continue;}
			//Get Centre Points of Beams in properties
			ptBmNewCen=ptBmNewCen-bmVecY*dCurrWidth/2;
			ptBmNewCen.vis();
			//Create Beams
			//Resize First Beam
			Beam bmNew;
			if(j==0)
			{
				bmCurr.setD(bmVecY,dCurrWidth);
				//get translation vector
				Vector3d vecMove=ptBmNewCen-ptBmCen;
				bmCurr.transformBy(vecMove);
				//Reset Name and Material
				bmCurr.setName(sCurrName);
				bmCurr.setMaterial(sCurrMaterial);
				bmCurr.setType(_kHeader);				
			}
			else
			{
				bmNew.dbCreate(ptBmNewCen,bmVecX,bmVecY,bmVecZ,dBmCurrLenth,dCurrWidth,dBmCurrDepth);
				bmNew.setName(sCurrName);
				bmNew.setMaterial(sCurrMaterial);
				bmNew.setColor(nBmColor);
				bmNew.assignToGroups(bmCurr);
				bmNew.setType(_kHeader);
			}
			//Get New Beams Edge at mid point to get next beam's centre point
			ptBmNewCen=ptBmNewCen-bmVecY*dCurrWidth/2;
		}
		

	}
	else
	{
		Group gp[]=bmCurr.groups();
		reportNotice("Beam " + sCurrID+" in " +gp[0]+ " not same width as properties"+"\n");
	}

}


eraseInstance();
return;
























#End
#BeginThumbnail



#End
