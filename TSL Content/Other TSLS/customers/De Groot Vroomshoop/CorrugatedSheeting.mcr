#Version 7
#BeginDescription
v: 1.0 Initial Version Date: 07/May/2007  Author: Alberto Jena (aj@hsb-cad.com)
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// // ########################################################################
// Script			:  
// Description	: 
// Author		: 
// Date			: 
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
//
//
// #########################################################################


// basics and props
	U(1,"mm");
	String sArNY[] = { T("|No|"), T("|Yes|")};
	//PropInt nXX(0, 0, T("Int"));
	//PropDouble dXX(0, 0, T("Double"));
	//PropString sXX(0, "hsbCAD", T("String"));
	PropDouble dWaveA(0, U(150), T("|Dimension A|"));
	PropDouble dWaveB(1, U(20), T("|Dimension B|"));
	PropDouble dOhangTop(2, U(10), T("|Overhang Top|"));
	PropDouble dOhangBottom(3, U(30), T("|Overhang Bottom|"));
	PropDouble dOhangSide(4, U(15), T("|Dimension Side|"));
	PropDouble dLength(5, U(2000), T("|Sheet Length|"));
	PropDouble dWidth(6, U(600), T("|Sheet Width|"));
	PropDouble dOlapHor(7, U(20), T("|Overlap Horizontal|"));
	PropDouble dOlapVer(8, U(20), T("|Overlap Vertical|"));
	//PropDouble dThick(9, U(1), T("|Thickness|"));
	double dThick = U(1);
// on insert
	if (_bOnInsert)
	{	
		showDialogOnce();
		
		ERoofPlane roofplane = getERoofPlane();
		_Entity.append(roofplane);
		
		if (_Entity.length()==0) return;
		ERoofPlane roofpl = (ERoofPlane)_Entity[0];
		
		return;
	}	
//end on insert________________________________________________________________________________


	// declare standards
	if (_Entity.length() < 1)
	{
		eraseInstance();
		return;
	}
	
	ERoofPlane roofpl = (ERoofPlane) _Entity[0];
		
	if (!roofpl.bIsValid())
	{
		reportNotice(T("|No Valid Roof|"));
		eraseInstance();
		return;	 
	}
		
	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = roofpl.coordSys();
	ptOrg = cs.ptOrg();	
	_Pt0 = ptOrg;
	
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
	//vx.vis(ptOrg, 1);
	//vy.vis(ptOrg, 3);
	//vz.vis(ptOrg, 150);
	
	PLine plEnvel = roofpl.plEnvelope();
	plEnvel.vis(1);

	Point3d ptArr[]=plEnvel.vertexPoints(TRUE);
		
	if (ptArr.length()<1)
	{
		eraseInstance();
		return;
	}
	
	Plane plRoof(ptOrg, vz);
		 
	Point3d ptMid;
	ptMid.setToAverage(ptArr);
	//ptMid=ptMid+vz*((dWaveB+dThick)*2);
		
	Display dp(-1);
	
	Point3d ptLeft;
	Point3d ptRight;
	double dMax=0;
	double dMin=0;
	for(int i=0; i<ptArr.length(); i++)
	{
		if (((ptArr[i]-ptMid).dotProduct(vx))<dMin)
		{
			dMin=((ptArr[i]-ptMid).dotProduct(vx));
			ptLeft=ptArr[i];
		}
		if (((ptArr[i]-ptMid).dotProduct(vx))>dMax)
		{
			dMax=((ptArr[i]-ptMid).dotProduct(vx));
			ptRight=ptArr[i];
		}
	}
	ptRight.vis();

	Point3d ptTop;
	Point3d ptBottom;
	dMax=0;
	dMin=0;
	for(int i=0; i<ptArr.length(); i++)
	{
		if (((ptArr[i]-ptMid).dotProduct(vy))<dMin)
		{
			dMin=((ptArr[i]-ptMid).dotProduct(vy));
			ptBottom=ptArr[i];
		}
		if (((ptArr[i]-ptMid).dotProduct(vy))>dMax)
		{
			dMax=((ptArr[i]-ptMid).dotProduct(vy));
			ptTop=ptArr[i];
		}
	}
	ptBottom.vis();
	ptTop.vis();

	Line lnTop(ptTop, vx);
	Line lnBottom(ptBottom, vx);
	Line lnLeft(ptLeft, vy);
	Line lnRight(ptRight, vy);
	
	Point3d ptTopLeft = lnTop.closestPointTo(lnLeft);
	Point3d ptTopRight = lnTop.closestPointTo(lnRight);
	Point3d ptBottomLeft = lnBottom.closestPointTo(lnLeft);
	Point3d ptBottomRight = lnBottom.closestPointTo(lnRight);
	
	ptTopLeft=ptTopLeft-vx*dOhangSide+vy*dOhangTop;
	ptTopRight=ptTopRight+vx*dOhangSide+vy*dOhangTop;
	ptBottomLeft=ptBottomLeft-vx*dOhangSide-vy*dOhangBottom;
	ptBottomRight=ptBottomRight+vx*dOhangSide-vy*dOhangBottom;
	
	ptTopLeft.vis(2);
	ptTopRight.vis(1);
	ptBottomLeft.vis(1);
	ptBottomRight.vis(1);

	PLine plCutOut(vz);
	plCutOut.addVertex(ptBottomLeft);
	plCutOut.addVertex(ptBottomRight);
	plCutOut.addVertex(ptTopRight);
	plCutOut.addVertex(ptTopLeft);
	plCutOut.close();
		
	Body bdRoof;
	
	ptBottomLeft=ptBottomLeft-vx*(dWaveA*0.75)-vy*U(20);
	//ptBottomLeft=ptBottomLeft-vy*U(20);
	ptBottomLeft=ptBottomLeft+vz*((dWaveB*.5)+dThick);
	for (int i=0; vx.dotProduct(ptBottomLeft-ptMid)<vx.dotProduct(ptBottomRight-ptMid); i++)
	{
		
		PLine plWave(vy);
		plWave.addVertex(ptBottomLeft);
		plWave.addVertex(ptBottomLeft+vx*(dWaveA*0.5), ptBottomLeft+vx*(dWaveA*0.25)+vz*(dWaveB*0.5));
		plWave.addVertex(ptBottomLeft+vx*(dWaveA), ptBottomLeft+vx*(dWaveA*0.75)-vz*(dWaveB*0.5));
		//plWave.addVertex(ptMid+vx*(dWaveA*0.5), 1);
		//plWave.addVertex(ptMid+vx*(dWaveA), -1);
	
		plWave.addVertex(ptBottomLeft+vx*(dWaveA+dThick));
		plWave.addVertex(ptBottomLeft+vx*((dWaveA*0.5)-dThick), ptBottomLeft+vx*((dWaveA*0.75))-vz*((dWaveB*0.5)+dThick));
		plWave.addVertex(ptBottomLeft+vx*(dThick), ptBottomLeft+vx*(dWaveA*0.25)+vz*((dWaveB*0.5)-dThick));

		//plWave.addVertex(ptMid+vx*(dWaveA+dThick));
		//plWave.addVertex(ptMid+vx*(dWaveA*0.5-dThick), 1);
		//plWave.addVertex(ptMid+vx*(dThick),-1);
		plWave.close();
		
		Body bdLeft(plWave, vy*U(10000), 1);
		bdRoof.addPart(bdLeft);
		//dp.draw(bdLeft);
		ptBottomLeft=ptBottomLeft+vx*(dWaveA);
	}
	
	FreeProfile fpShape (plCutOut, ptBottomRight+vx*U(20));
	//fpShape.cuttingBody().vis();
	bdRoof.addTool(fpShape);
	dp.draw(bdRoof);
	
	double dRoofLength=abs(vx.dotProduct(ptTopLeft-ptTopRight));
	double dRoofWidth=abs(vy.dotProduct(ptBottomLeft-ptTopLeft));
	double dQty=0;
	
	while(dRoofLength>0)
	{
		dQty++;
		dRoofLength=dRoofLength-dWidth+dOlapHor;
	}
	double dQtyInLine=dQty;
	dQty=0;
	while(dRoofWidth>0)
	{
		dQty=dQty+dQtyInLine;
		dRoofWidth=dRoofWidth-dLength+dOlapVer;
	}
	
	
	//void dxaout(String strKey, String strValue); // sets the key, value couple in the DXA of the entity
	
	Group grp("House\\Wall");
	grp.addEntity(_ThisInst);
	
	exportToDxi(TRUE);
	dxaout("Width", dWidth);
	dxaout("Length", dLength);
	dxaout("Amount", dQty);
	
	
	
	
	
	
	
	

	//assignToElementGroup(roofpl, TRUE,0, 'E');
#End
#BeginThumbnail

#End
