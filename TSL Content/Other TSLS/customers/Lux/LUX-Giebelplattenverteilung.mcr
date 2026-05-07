#Version 7
#BeginDescription
Version 1.1   22.02.2005   th@hsb-systems.de
   - Verteilungsregeln für Stäbe und Platten ergänzt
Version 1.0   18.02.2005   th@hsb-systems.de
   - erzeugt Plattenverteilung ausgehend von den Öffnungen
     nach außen, zwischen Öffnungen von links nach rechts

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	PropDouble dModule(0,U(650),T("Module"));
	PropDouble dShHeight(1,U(2800),T("Sheeting Length"));
	PropDouble dShWidth(2,U(1250),T("Sheeting Width"));
	PropDouble dGapV(3,U(0),T("Vertical Gap"));	
	PropDouble dGapH(4,U(0),T("Horizontal Gap"));	
	int nArZn[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZn(0,nArZn,T("Zone"),5);

// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		return;
	}	


// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d pt0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	_Pt0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// collect openings from element
	Opening op[0];
	op = el.opening();

// sort openings along element X
	Opening opTmp;
	for (int i = 0; i < op.length(); i++){
		for (int j = 0; j < op.length()-1; j++){
			double dDist0 = vx.dotProduct(_Pt0 - op[j].coordSys().ptOrg());
			double dDist1 = vx.dotProduct(_Pt0 - op[j+1].coordSys().ptOrg());
			if (dDist0 > dDist1 ){
				opTmp= op[j+1];
				op[j+1] = op[j];
				op[j] = opTmp;
			}
		}
	}

// collect extreme points of opening / LOP
	Point3d ptOpAll[0];
	for (int o = 0; o < op.length(); o++){
		ptOpAll.append(op[o].plShape().vertexPoints(TRUE));
		TslInst tslList[] = op[o].tslInstAttached();
		for (int i = 0; i < tslList.length(); i++) {
			String sTSLName = tslList[i].scriptName();
			sTSLName.makeUpper();
			if (sTSLName == "LOP"){
				Map mapLop;
				mapLop = tslList[i].map();
				if (mapLop.hasPoint3d("pShL"))
					ptOpAll.append(mapLop.getPoint3d("pShL"));
				if (mapLop.hasPoint3d("pShR"))
					ptOpAll.append(mapLop.getPoint3d("pShR"));
			}
		}//next i
	}//next o
	ptOpAll=Line(_Pt0,vx).orderPoints(ptOpAll);


//Display
	Display dp(-1);
	dp.draw(scriptName(),_Pt0, _XW,_YW,0,0,_kDeviceX);

	Point3d ptELExtr[0];
	ptELExtr= el.plOutlineWall().vertexPoints(TRUE);//dlSh.collectDimPoints(sh,_kLeftAndRight);
	ptELExtr=Line(_Pt0,vx).orderPoints(ptELExtr);

//declare Split vars
	Point3d ptSplit[0];
	Point3d ptStud[0];
	int nSplit;
	Vector3d vxSplit = -vx;
	nSplit = vxSplit.dotProduct(ptELExtr[0] - ptOpAll[0])/dShWidth;

// only action if at least one opening attached
	if (op.length() <=0){
		eraseInstance();
		return;
	}

// collect split points at left and right eave of element
	Point3d ptX = ptOpAll[0];
	ptSplit.append(ptX - vy * vy.dotProduct(ptX-_Pt0));
	for (int o = 0; o < 2; o++){
		for (int i = 0; i <nSplit; i++){
			ptX .transformBy(vxSplit*dShWidth);
			ptSplit.append(ptX - vy * vy.dotProduct(ptX-_Pt0));
			ptStud.append(ptX - vy * vy.dotProduct(ptX-_Pt0));
			
		}	
		vxSplit = -vxSplit;
		nSplit = vxSplit.dotProduct(ptELExtr[ptELExtr.length()-1] - ptOpAll[ptOpAll.length()-1])/dShWidth;
		ptX = ptOpAll[ptOpAll.length()-1];
		ptSplit.append(ptX - vy * vy.dotProduct(ptX-_Pt0));
	}

//vis extremes and script
	ptOpAll[0].vis(0);
	ptOpAll[ptOpAll.length()-1].vis(1);
	ptELExtr[0].vis(2);
	ptELExtr[ptELExtr.length()-1].vis(3);

	Sheet shToSplit, shSplit[0];
	//shToSplit = sh[0];
	for (int i = 0; i < ptStud.length(); i++)
		el.setDistributionStudLocation(ptStud[i]); 
	for (int i = 0; i < ptSplit.length(); i++){
		ptSplit[i].vis(i);
		el.setSheetCutLocation(nZn, ptSplit[i]); 
	}


//assigning
	assignToElementGroup(el,TRUE,0,'E');


#End
#BeginThumbnail

#End
