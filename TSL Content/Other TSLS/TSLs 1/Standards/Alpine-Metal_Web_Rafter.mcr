#Version 8
#BeginDescription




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
// basics and props
U(1,"mm");

PropDouble dBmHeight(0,U(47),T("|Beams Height|"));
//PropDouble dBase(1,U(10),T("|Base Offset|"));

//PropDouble dOff(2,U(10),T("Top MP Offset|"));
//PropDouble dOff(3,U(10),T("|Bottom MP Offset|"));

PropDouble dThick(1,U(1),T("|Plate Thickness|"));

String strDetailUp[]={T("|Detail 1|"),T("|Detail 2|")};
PropString pRafterDetailTop(0, strDetailUp,T("|Rafter Detail Top|"));
int nDetailTop=strDetailUp.find(pRafterDetailTop);

PropString pRafterDetailBottom(1, strDetailUp,T("|Rafter Detail Bottom|"));
int nDetailBottom=strDetailUp.find(pRafterDetailBottom);

if(_bOnInsert){
	showDialog();
	
	PrEntity ssE(T("Select a set of rafters"),Beam());
	if( ssE.go() ) {
		_Beam = ssE.beamSet();
	}

	_Element.append( getElement(T("Select bottom element")));

	_Beam.append(getBeam(T("Select ridge Beam")));

	TslInst tsl;
	String sScriptName= scriptName(); // name of the script;
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Entity lstEnts[0];
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];

	//Parameters for clone tsl		
	lstPropInt.setLength(0);
	lstPropString.setLength(0);
	lstPropDouble.setLength(0);		

	lstPropDouble.append(dBmHeight);
	//lstPropDouble.append(dBase);
	lstPropDouble.append(dThick);
	lstPropString.append(pRafterDetailTop);
	lstPropString.append(pRafterDetailBottom);
	
	lstEnts.append(_Element[0]);

	for(int i=0;i<_Beam.length()-1;i++)
	{
		Beam bmTop=_Beam[i];	
		lstBeams.setLength(0);
		lstBeams.append(bmTop);
		lstBeams.append(_Beam[_Beam.length()-1]);
		tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
	}
	eraseInstance();
	return;
}


//one wall unless
if(_Beam.length()<1)
	return;
//

double dOff=0;



//--------------checking beam in the map
/////////fascia map
if(_Map.hasEntity("bmBottom"))
{
	Entity ent = _Map.getEntity("bmBottom"); //if exist is deleted
	ent.dbErase();
}
	
//verify if element is valid
	if (_Beam.length()<2)
	{
		eraseInstance();
		return;
	}
	
	Beam bmTop=_Beam[0];
	Beam bmRidge=_Beam[1];
	
	Element el=_Element[0];
	if (!el.bIsValid())
	{
		eraseInstance();
		return;
	}
		
	CoordSys cs=bmTop.coordSys();
	Vector3d vx=cs.vecX();
	if (vx.dotProduct(_ZW)<0)
		vx=-vx;

	Vector3d vz=bmTop.vecD(_ZW);
	
	vz=bmTop.vecD(_ZW);
	
	Vector3d vy=vx.crossProduct(vz);
	vy=-vy;
	_Pt0=bmTop.ptCen();
	
	vx.vis(_Pt0, 1);
	vy.vis(_Pt0, 3);
	vz.vis(_Pt0, 150);
	
	Display dp(-1);
	
	double dBmOrgLenght=0;// original beam Length
	double dBmOrgHeight=0;// original beam Height
	double dBmOrgWidth=0;// original beam Width
	
	if (_Map.hasDouble("dBmOrgLenght"))
		dBmOrgLenght=_Map.getDouble("dBmOrgLenght");
	else
		dBmOrgLenght=bmTop.dL();

	if (_Map.hasDouble("dBmOrgHeight"))
		dBmOrgHeight=_Map.getDouble("dBmOrgHeight");
	else
		dBmOrgHeight=bmTop.dD(vz);
	
	if (_Map.hasDouble("dBmOrgWidth"))
		dBmOrgWidth=_Map.getDouble("dBmOrgWidth");
	else
		dBmOrgWidth=bmTop.dD(vy);
	
	
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,2);
	vz.vis(_Pt0,3);
	
	Point3d ptCenter;
	
	if (_Map.hasPoint3d("ptCenter"))
		ptCenter=_Map.getPoint3d("ptCenter");
	else
		ptCenter=bmTop.ptCen();

	int nExecutionMode=1;
	
	if (_Map.hasInt("nExecutionMode"))
		nExecutionMode=_Map.getInt("nExecutionMode");

	_Map.setDouble("dBmOrgLenght", dBmOrgLenght);
	_Map.setDouble("dBmOrgHeight", dBmOrgHeight);
	_Map.setDouble("dBmOrgWidth", dBmOrgWidth);
	_Map.setPoint3d("ptCenter", ptCenter, _kAbsolute);

	//base of the metalpart in the front side (right)
	Point3d ptBaseMetalB;
	if (_Map.hasPoint3d("ptBaseMetalB"))
		ptBaseMetalB=_Map.getPoint3d("ptBaseMetalB");
	else
		ptBaseMetalB=ptCenter-vx*dBmOrgLenght*.5+vz*dBmOrgHeight*.5-vy*dBmOrgWidth*.5;

	ptBaseMetalB.vis(4);
	
	//Point3d ptBmExt=ptCenter+vx*dBmOrgLenght*.5;  //point located in the extream of the beam 
	Point3d ptBmExt;
	if (_Map.hasPoint3d("ptBmExt"))
		ptBmExt=_Map.getPoint3d("ptBmExt");
	else
		ptBmExt=ptCenter+vx*dBmOrgLenght*.5;


	ptBmExt.vis(7);

//	Point3d ptBaseYpos=ptCenter-vx*dBmOrgLenght*.5+vz*dBmOrgHeight*.5-vz*dBmHeight;  // point for the beam cut
//	Point3d ptBaseYneg=ptCenter-vx*dBmOrgLenght*.5-vz*dBmOrgHeight*.5;// point where the new beam is created
//	ptBaseYpos.vis(2);
//	ptBaseYneg.vis(4);


if (nExecutionMode)
{
	bmTop.setD(vz, dBmHeight);
	int nColor=bmTop.color();
	
	Element elBm=bmTop.element();
	
	//new beam creation and set it in the map
	Beam bmBottom=bmTop.dbCopy();
	//_Map.setEntity("bmBottom",bmBottom);
	
	double dDistToMove=(dBmOrgHeight*0.5)-(dBmHeight*0.5);
	double dDistToMoveBlocking=dBmHeight;
	
	double dAng=_ZW.angleTo(vz);
	double dAngX=_ZW.angleTo(vx);
	
	dDistToMove=dDistToMove/cos(dAng);
	dDistToMoveBlocking=dDistToMoveBlocking/sin(dAngX);
	
	bmTop.transformBy(_ZW*dDistToMove);
	bmBottom.transformBy(-_ZW*dDistToMove);
	
	Vector3d vzEl=el.vecZ();
	if (vzEl.dotProduct(vz)<0)
	{
		vzEl=-vzEl;
	}
	
	//Element Side
	PLine plOutWall=el.plOutlineWall();
	
	Point3d ptAllVertex[]=plOutWall.vertexPoints(false);
	Line ln (el.ptOrg(), vzEl);
	ptAllVertex=ln.projectPoints(ptAllVertex);
	ptAllVertex=ln.orderPoints(ptAllVertex);
	
	Point3d ptPlane=ptAllVertex[0];
	Plane plnZ(ptPlane, vzEl);
	

	Line lnBeamCenter (bmTop.ptCen(), vx);
	
	Body bd=bmTop.realBody();
	Point3d ptExtremeBm[]=bd.intersectPoints(lnBeamCenter);
	Point3d ptTop=ptExtremeBm[ptExtremeBm.length()-1];
	Point3d ptBottom=ptExtremeBm[0];
	ptTop=Line(ptCenter, vx).closestPointTo(Line(ptTop, _ZW));
	ptBottom=Line(ptCenter, vx).closestPointTo(Line(ptBottom, _ZW));
	
	ptBmExt=ptTop;
	_Map.setPoint3d("ptBmExt", ptBmExt, _kAbsolute);
	
	//Point over the inside of the element
	Point3d ptCreateBottom=Line(ptCenter, vx).intersect(plnZ, 0);;
	
	Beam bmBlockingDown1;
	Beam bmBlockingDown2;
	
	Beam bmBlockingUp1;
	Beam bmBlockingUp2;
	
	Beam bmAllNew[0];
	
	Vector3d vxNew=_ZW;
	Vector3d vyNew=vy;
	Vector3d vzNew=vxNew.crossProduct(vyNew);
	
	bmBlockingDown1.dbCreate(ptCreateBottom-vx*(dDistToMoveBlocking*0.5), vxNew, vyNew, vzNew, U(10), dBmOrgWidth, dBmHeight, 0, 0,0);
	bmBlockingDown2=bmBlockingDown1.dbCopy();
	bmBlockingDown2.transformBy(-vx*dDistToMoveBlocking);
	bmAllNew.append(bmBlockingDown1);
	bmAllNew.append(bmBlockingDown2);
	
	
	ptBaseMetalB=ptCreateBottom-vx*(dDistToMoveBlocking*0.5)+vz*dBmOrgHeight*.5-vy*dBmOrgWidth*.5;
	
	bmBlockingDown1.stretchStaticTo(bmTop, true);
	bmBlockingDown1.stretchStaticTo(bmBottom, true);
	

	bmBlockingDown2.stretchStaticTo(bmTop, true);
	bmBlockingDown2.stretchStaticTo(bmBottom, true);
	
	if (nDetailBottom==0)
	{
		Beam bmBlockingVeryBottom;
		bmBlockingVeryBottom.dbCreate(ptBottom+vx*(dDistToMoveBlocking*0.5), vxNew, vyNew, vzNew, U(10), dBmOrgWidth, dBmHeight, 0, 0,0);
		bmBlockingVeryBottom.stretchStaticTo(bmTop, true);
		bmBlockingVeryBottom.stretchStaticTo(bmBottom, true);
		bmAllNew.append(bmBlockingVeryBottom);
		
		ptBaseMetalB=ptBottom+vx*(dDistToMoveBlocking*2)+vz*dBmOrgHeight*.5-vy*dBmOrgWidth*.5;
	}
	
	_Map.setPoint3d("ptBaseMetalB", ptBaseMetalB, _kAbsolute);
	
	Line lnBeam (ptCenter-vz*dBmOrgHeight*0.5, vx);
	Point3d ptBottomBm=lnBeam.intersect(plnZ, 0);
	Cut ctDown(ptBottomBm, -_ZW);

	if(nDetailBottom==1)
	{
		bmBottom.addToolStatic(ctDown);
		bmBlockingDown2.addToolStatic(ctDown);
	}
	
	//Top Details
	
	bmBlockingUp1.dbCreate(ptTop-vx*(dDistToMoveBlocking*0.5), vxNew, vyNew, vzNew, U(10), dBmOrgWidth, dBmHeight, 0, 0,0);
	bmBlockingUp2=bmBlockingUp1.dbCopy();
	bmBlockingUp2.transformBy(-vx*dDistToMoveBlocking);
	bmAllNew.append(bmBlockingUp1);
	bmAllNew.append(bmBlockingUp2);
	
	bmBlockingUp1.stretchStaticTo(bmTop, true);
	bmBlockingUp2.stretchStaticTo(bmTop, true);
	
	if(nDetailTop==0)
	{
		bmBlockingUp1.stretchStaticTo(bmBottom, true);
		bmBlockingUp2.stretchStaticTo(bmBottom, true);
	}
	else if(nDetailTop==1)
	{
		bmBlockingUp1.stretchStaticTo(bmRidge, true);
		bmBlockingUp2.stretchStaticTo(bmRidge, true);
		
		bmBottom.stretchStaticTo(bmBlockingUp2, true);
	}
	
	if (elBm.bIsValid())
	{
		for (int i=0; i<bmAllNew.length(); i++)
		{
			bmAllNew[i].setColor(nColor);
			bmAllNew[i].assignToElementGroup(elBm, true, 0, 'Z');
		}
	}
	
	
	_Map.setInt("nExecutionMode", 0);
}	
	
//	eraseInstance();
//	return;
	

	double dTotLenMP=abs(vx.dotProduct(ptBaseMetalB-ptBmExt));		//total distance between (ptBaseMatal part and the extream of the beam)
	double dSumMet=(U(297)*2)+dOff+dOff;// metal part total length
	int nPointsMP=dTotLenMP/dSumMet;
	
	double a=dTotLenMP-(dSumMet*nPointsMP);
	while(dTotLenMP-(dSumMet*nPointsMP)>U(50))
	{
		a=dTotLenMP-(dSumMet*nPointsMP);
		dOff+=5;
		dSumMet=(U(297)*2)+dOff+dOff;
		nPointsMP=dTotLenMP/dSumMet;
	}
	//points where the metal part will be located
	Point3d ptMetalParts[0];
	
	for(int j=0;j<nPointsMP;j++)
	{
		Point3d ptMp=ptBaseMetalB+vx*dSumMet*j;
		ptMetalParts.append(ptMp);
	}
		
	for (int k=0;k<ptMetalParts.length();k++)
	{
		//creating the metal parts
		Point3d ptTopHd0=ptMetalParts[k]+vx*U(57);
		Point3d ptTopHd1=ptMetalParts[k]-vz*U(38);
		Point3d ptTopHd2=ptTopHd1+vx*U(55);
		Point3d ptTopL3=ptTopHd2+vx*U(153)-vz*U(210);
		Point3d ptBottHd4=ptTopL3-vz*U(17);
		Point3d ptBottHd5=ptBottHd4+vx*U(19)-vz*U(23);
		Point3d ptBottHd6=ptBottHd5+vx*U(70);
	//	ptBottHd6.vis(3);
		Point3d ptBottHd7=ptBottHd6+vz*U(40);
		Point3d ptBottHd8=ptBottHd7-vx*U(56);
		Point3d ptBottL9=ptBottHd8-vx*U(153)+vz*U(210);
		Point3d ptTopHd10=ptBottL9+vz*U(11);
	
		//creating base point for the  mirror
	
		Point3d ptBaseMirror=ptBottHd6+vx*dOff-vy*dThick*.5;  
	//	ptBaseMirror.vis(3);
	
		PLine plMet;
		plMet.addVertex(ptMetalParts[k]);
		plMet.addVertex(ptTopHd1);
		plMet.addVertex(ptTopHd2);
		plMet.addVertex(ptTopL3);
		plMet.addVertex(ptBottHd4);
		plMet.addVertex(ptBottHd5);
		plMet.addVertex(ptBottHd6);
		plMet.addVertex(ptBottHd7);
		plMet.addVertex(ptBottHd8);
		plMet.addVertex(ptBottL9);
		plMet.addVertex(ptTopHd10);
		plMet.addVertex(ptTopHd0);
	
		///sumar las distancias de cada metal part luego los dos offsets mas otro metal part
		plMet.close();
	//	plMet.vis(-1);
	
		Body bdMetPart(plMet,-vy*dThick,1);
		//if(nSite==0||nSite==2)
		{
			dp.draw(bdMetPart);
		}
		//--------body for the left side
		Body bdMetPartL=bdMetPart; 
		bdMetPartL.transformBy(vy*(dBmOrgWidth+dThick));
		//if(nSite==1||nSite==2)
		{
			dp.draw(bdMetPartL);
		}
		///------------------------------------
	
	
		// mirror in the right side of the beam
		bdMetPart.transformBy(vx*dOff);
			
		CoordSys cs2(ptBaseMirror,vx,vy,vz);
		cs2.setToRotation(180,vz,ptBaseMirror);
		bdMetPart.transformBy(cs2);
		//if(nSite==0||nSite==2)
		{
			dp.draw(bdMetPart);
		}
		
		// ---------body for the left side 
		Body bdMetPartLMirr=bdMetPart;
		bdMetPartLMirr.transformBy(vy*(dBmOrgWidth+dThick));
		//if(nSite==1||nSite==2)
		{
			dp.draw(bdMetPartLMirr);
		}
	
		//setDependencyOnBeamLength(bmTop);
	}


#End
#BeginThumbnail




#End
