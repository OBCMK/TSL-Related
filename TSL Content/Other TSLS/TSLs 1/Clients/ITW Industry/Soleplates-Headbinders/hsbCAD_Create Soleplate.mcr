#Version 8
#BeginDescription
v:1.2: review angle soleplate (11/Oct/2007) 
Author: Alberto Jena (aj@hsb-cad.com






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
//-----------------------------------------------------------------------------------------------------------------------------------
//                                                                         Properties

PropString sGrpNm(0, "Soleplates", T("Set group name"));

PropDouble dWSolePlate(0, U(140), T("Specify width of soleplates"));

String arSYesNo[] = {T("Yes"), T("No")};
int arNTrueFalse[] = {TRUE, FALSE};
PropString sUseWidthBP(1, arSYesNo, T("Use current bottomplate width"));
int nUseWidthBP = arNTrueFalse[ arSYesNo.find(sUseWidthBP,0) ];

PropDouble dH1SolePlate(1, U(38), T("Height of soleplate 1"));
PropDouble dH2SolePlate(2, U(47), T("Height of soleplate 2"));
PropDouble dH3SolePlate(3, U(38), T("Height of soleplate 3"));
PropDouble dH4SolePlate(4, U(0), T("Height of soleplate 4"));


//-----------------------------------------------------------------------------------------------------------------------------------
//                                                                           Insert

if(_bOnInsert){
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
	
	PrEntity ssE("\n"+T("Select a set of elements"),Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	showDialogOnce();
	return;
}

if( _Element.length()==0 ){
	eraseInstance();
	return;
}

double arDHSolePlate[] = {
	dH1SolePlate,
	dH2SolePlate,
	dH3SolePlate,
	dH4SolePlate
};


//-----------------------------------------------------------------------------------------------------------------------------------
//                                      Loop over all elements. Check beamtype and copy BottomPlate

int arNBmType[] = {
	_kSFBottomPlate
};

ElementWall elWall[0];
String strWallNames[0];

for( int e=0; e<_Element.length(); e++ )
{
	ElementWall el = (ElementWall) _Element[e];
	if (el.bIsValid())
	{
		elWall.append(el);
		strWallNames.append(el.code()+el.number());
	}
}

for( int e=0; e<elWall.length(); e++ )
{
	ElementWall el = (ElementWall) elWall[e];

	_Pt0=el.ptOrg();	
	Line lnX (el.ptOrg(), el.vecX());
	
	Group grp = el.elementGroup();
	Group grpSolePlate( grp.namePart(0) + "\\" +grp.namePart(1) + "\\" + sGrpNm );
			
	Beam arBm[] = el.beam();
	Beam bmSolePlateUnique;
	
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		
		if( arNBmType.find(bm.type()) != -1 ){
			if( nUseWidthBP ){
				dWSolePlate.set(bm.dD(el.vecZ()));
			}
			double dHBottomPlate = bm.dD(el.vecY());
			Vector3d vTransform;
			double dTransform  = 0.5 * dHBottomPlate;
			for( int j=0;j<arDHSolePlate.length();j++ ){
				double dHSolePlate = arDHSolePlate[j];
				if( dHSolePlate == 0 )break;
				dTransform = dTransform + 0.5 * dHSolePlate;
											
				Beam bmSolePlate = bm.dbCopy();
				bmSolePlate.setD( el.vecY(), dHSolePlate );
				bmSolePlate.setD( el.vecZ(), dWSolePlate );
				bmSolePlate.setColor(6);
				bmSolePlate.assignToElementGroup(el);
				bmSolePlate.setType(_kAnyType);
				
				grpSolePlate.addEntity( bmSolePlate );
									
				vTransform = -el.vecY() * dTransform;
				bmSolePlate.transformBy(vTransform);
				
				dTransform = dTransform + 0.5 * dHSolePlate;
				if (bmSolePlateUnique.bIsValid())
					bmSolePlateUnique.dbJoin(bmSolePlate);
				else
				{
					bmSolePlateUnique = bmSolePlate.dbCopy();
					bmSolePlate.dbErase();
				}
			}
		}
	}
	
	PLine plOut=el.plOutlineWall();
	Point3d ptExt[]=plOut.vertexPoints(TRUE);
	Point3d ptCenter;
	ptCenter.setToAverage(ptExt);
	ptCenter.vis();
	
	double dDistToCenter=abs(el.vecX().dotProduct(el.ptOrg()-ptCenter));
	
	
	//ptLeftEl=plOut.ptStart();ptLeftEl.vis(2);
	//ptRightEl=plOut.ptMid();ptRightEl.vis(2);
	
	Element elCon[0];
	elCon = el.getConnectedElements();
	for (int i=0; i<elCon.length(); i++)
	{
		Element elC=elCon[i];//dPosZOutlineFront
		PLine plOutConEl=elC.plOutlineWall();
		Point3d ptExtConWall[]=plOutConEl.vertexPoints(TRUE);
		Point3d ptCenterConWall;
		ptCenterConWall.setToAverage(ptExtConWall);
		ptCenterConWall.vis();
		
		double dAngle=abs(elC.vecX().dotProduct(el.vecX()));
		
		if (dAngle > 0.98) continue; //Parallel Walls
		
		
		if (dAngle > 0.05) // Angle Walls
		{
			Point3d ptIntersection;
			for (int j=0; j<ptExt.length(); j++)
			{
				if (plOutConEl.isOn(ptExt[j]))
					ptIntersection=ptExt[j];
			}
			
			Vector3d vecXMain=el.vecX();
			Vector3d vecXCon=elC.vecX();
			if (vecXMain.dotProduct(ptIntersection-ptCenter)<0)
				vecXMain=-vecXMain;
			if (vecXCon.dotProduct(ptIntersection-ptCenterConWall)<0)
				vecXCon=-vecXCon;
				
			Vector3d vecCutNormal=vecXMain+vecXCon;
			vecCutNormal.normalize();
			
			Vector3d vecCut=el.vecY().crossProduct(vecCutNormal);
			vecCut.vis(ptIntersection);
			
			if (vecCut.dotProduct(vecXMain)<0)
				vecCut=-vecCut;
				
			Cut ct (ptIntersection, vecCut);
			bmSolePlateUnique.addToolStatic(ct, 1);

			//ptExt // Vertex Point of element
			//ptExtConWall
			//reportNotice ("Aqui");
			continue;
		}
		
		String strName=elC.code()+elC.number();
		
		int nAux = strWallNames.find(strName,-1);
		if (nAux==-1) continue;

		double dThick=abs(elC.dPosZOutlineBack());
		Line lnFrontCon(elC.ptOrg(), elC.vecX());
		Line lnBackCon(elC.ptOrg()-elC.vecZ()*dThick, elC.vecX());
		Point3d ptIntersect[0];
		ptIntersect.append(lnX.closestPointTo(lnFrontCon));
		ptIntersect.append(lnX.closestPointTo(lnBackCon));
		Point3d ptCenterCon;
		ptCenterCon.setToAverage(ptIntersect);
		ptCenterCon.vis(1);
		
		
		double dDistToCenterConWall=abs(elC.vecX().dotProduct(elC.ptOrg()-ptCenterConWall));
		
		if (abs(el.vecX().dotProduct(ptCenterCon-ptCenter))>dDistToCenter+U(5))
		{
			if (abs(elC.vecX().dotProduct(ptCenterCon-ptCenterConWall))<dDistToCenterConWall-U(dWSolePlate))
				continue;
			//Male
			Vector3d vecCut=el.vecX();
			if (el.vecX().dotProduct(ptCenterCon-ptCenter)<0)
				vecCut=-vecCut;
				
			Cut ct (ptCenterCon+vecCut*U(dWSolePlate)*0.5, vecCut);
			bmSolePlateUnique.addToolStatic(ct, 1);
		}		
		else
		{
			if (abs(el.vecX().dotProduct(ptCenter-ptCenterCon))<dDistToCenter-U(dWSolePlate))
				continue;

			//Female
			Vector3d vecCut=el.vecX();
			if (el.vecX().dotProduct(ptCenterCon-ptCenter)<0)
				vecCut=-vecCut;
			
			Cut ct (ptCenterCon-vecCut*U(dWSolePlate)*0.5, vecCut);
			bmSolePlateUnique.addToolStatic(ct, 1);

		}
	}
}



//-----------------------------------------------------------------------------------------------------------------------------------
//                                                                 Erase instance

eraseInstance();






#End
#BeginThumbnail







#End
