#Version 7
#BeginDescription
V: 1.5; (Change vector for Horizontal creation )Author: Roberto Hallo, rh@hsb-cad.com; Date: 2007/Jan/09
V: 1.4; Author: Roberto Hallo, rh@hsb-cad.com; Date: 2006/Dec/21.
V: 1.3; Author: Roberto Hallo, rh@hsb-cad.com; Date: 2006/Dec/19.
V: 1.2; Author: Roberto Hallo, rh@hsb-cad.com; Date: 2006/Dec/14.
V: 1.1; Author: Roberto Hallo, rh@hsb-cad.com; Date: 2006/Dec/07.
V: 1.0; Author: Roberto Hallo, rh@hsb-cad.com; Date: 2006/Nov/24.






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
// Units
U(1,"inch");

//PropDouble dFirstOffset (0, U(0), T("First Offset of Soffit Beam"));
double dFirstOffset=0;
PropDouble dBmHoriHei (1, U(0.375), T("Soffit Height"));
PropDouble dBmHoriWidth (2, U(11.5), T("Soffit Width"));

PropDouble dBmVerWidth (3, U(7.5), T("Fascia Height"));
PropDouble dBmVerHei (4, U(1.5), T("Fascia Width"));

PropDouble dBmRakeHeight (5, U(5.5),T("Rake Height "));
PropDouble dBmRakeWidth (6, U(1.5),T("Rake Width"));

PropDouble dBmGTrimHeight (7, U(3.5),T("Gable Trim Height"));
PropDouble dBmGTrimWidth (8, U(1.5),T("Gable Trim Width"));

//PropString strMaterial (0,"" , T("Beams Material"));
//PropString strName (1, "", T("Beams Name"));

String sArYesNoRake [] = {T("Yes"), T("No")};
PropString sYesNoRake (0,sArYesNoRake ,T("Create Fascia with Rake"),0);
int nYesNoRake = sArYesNoRake.find(sYesNoRake, 0);

PropInt nColorHori (0, 32, T("Color of Soffit Beam"));
PropInt nColorVer (1, 32, T("Color of Fascia Beam"));

/////////////////////////////////
if (_bOnInsert) 
{
	
	//_Pt0=getPoint (T("Select  First Point"));
	//_PtG.append(_Pt0);
	_PtG.append(getPoint (T("Select  First Point")));
	_PtG.append(getPoint(T("Select  Second Point")));
	
	/*
	PrEntity ssE("Select the roof plane ",ERoofPlane());
	if (ssE.go()) { // let the prompt class do its job, only one run
		Entity ents[0];
		ents = ssE.set(); 
		
		ERoofPlane roofpl = (ERoofPlane) ents[0];
		_Entity.append(roofpl);
	}
	*/
	showDialog();
		
	return;
}//end _bOnInsert

//_Map.getMap("__hsbCAD").getEntity("ROOFPLANE");

Point3d arPtGrips [0];

arPtGrips.append(_Pt0);
arPtGrips.append(_PtG[0]);

//RoofPlane
if(_Map.hasMap("__hsbCAD"))
{
	//_Map.getEntity("ROOFPLANE");
	Entity ent = _Map.getMap("__hsbCAD").getEntity("ROOFPLANE");
	//ent.dbErase();
	_Entity.append(ent);
	
}

/////////bmVertical map
if(_Map.hasEntity("bmFascia"))
{
	Entity ent = _Map.getEntity("bmFascia");
	ent.dbErase();
}

if(_Map.hasEntity("bmSoffit"))
{
	Entity ent = _Map.getEntity("bmSoffit");
	ent.dbErase();
}

if(_Map.hasEntity("bmRake"))
{
	Entity ent = _Map.getEntity("bmRake");
	ent.dbErase();
}

if(_Map.hasEntity("bmGTrim"))
{
	Entity ent = _Map.getEntity("bmGTrim");
	ent.dbErase();
}

if(_Map.hasEntity("bmNailer"))
{
	Entity ent = _Map.getEntity("bmNailer");
	ent.dbErase();
}

//Check Lookouts
	if(_Map.hasInt("nNumLooks_"))
	{
		int j = _Map.getInt("nNumLooks_");
		
		for(int k = 0;k<=j;k++)
		{
			if(_Map.hasEntity("bmLookout_"+k))
			{
				Entity ent = _Map.getEntity("bmLookout_"+k);
				ent.dbErase();
			}
		}//next k
	}


//_Map=Map();

//ERoofplane ast
ERoofPlane roofPl[0];
for (int i=0; i<_Entity.length(); i++)
{
	ERoofPlane roofPlaneTop = (ERoofPlane)_Entity[i];
	if (roofPlaneTop.bIsValid())
	{
		roofPl.append(roofPlaneTop);
	}
}

//Check if exists roofplanes
if(roofPl.length()==0)
{
	reportMessage("\n"+T( "Wrong number of roof"));
	eraseInstance();
	return;
}


if(arPtGrips.length()<2)
{
	reportMessage("\n" + T("Select two points of refence"));
	eraseInstance();
	return;
}

//roof pl envelope
PLine plOutRoof=(roofPl[0].plEnvelope());

ERoofPlane eroofPl = roofPl[0];

//roof plane vectors
CoordSys cs=eroofPl.coordSys();
Vector3d vx=cs.vecX();
Vector3d vy=cs.vecY();
Vector3d vz=cs.vecZ();

//_Pt0= arPtGrips[0];

vx.vis(_Pt0,1);
vy.vis(_Pt0,2);
vz.vis(_Pt0,3);

//Beam Vertical Length
	double ddistBetween = abs((arPtGrips[0]-arPtGrips[1]).length());

//Vector Between Points
	Vector3d vecBmX (arPtGrips[1]-arPtGrips[0]);
	vecBmX.normalize();
	vecBmX.vis(_Pt0);

	Vector3d vecBmZ ;
		
	double dddd = abs(_ZW.dotProduct(arPtGrips[1]-arPtGrips[0]));
	
//Kind of Fascia
int nType = TRUE;
	
//if(_ZW.dotProduct(_PtG[1]-_PtG[0])<0.01)
if(dddd<0.01)
{
	_Map.setInt("nType", nType);
	
	//if(!vecBmX.isCodirectionalTo(vx))//2007/01/09
	{
		vecBmX =  (arPtGrips[1]-arPtGrips[0]);
		vecBmX.normalize();
		//_Pt0 = arPtGrips[1];
		//arPtGrips.swap(0,1);
		vecBmX.vis(arPtGrips[0]);
	}
	
	vecBmZ = vecBmX.crossProduct(_ZW);
	vecBmZ.normalize();
	vecBmZ.vis(arPtGrips[0]);

	Beam bmFascia;
	bmFascia.dbCreate(arPtGrips[0], vecBmX, -_ZW, vecBmZ, ddistBetween, dBmVerWidth,dBmVerHei ,1, 1 ,1);
	bmFascia.setColor(nColorVer);
	bmFascia.setName("fascia");
	bmFascia.setMaterial("wp s4s");
	_Map.setEntity("bmFascia",bmFascia);

	//Point3d ptBmHoriBase = arPtGrips[0] - _ZW *dBmVerWidth- vecBmZ*dBmVerHei ;
	Point3d ptBmHoriBase = arPtGrips[0] - _ZW *dBmRakeHeight - vecBmZ*dBmVerHei ;
	ptBmHoriBase.vis();

	if(dFirstOffset !=0)
	{
		ptBmHoriBase = ptBmHoriBase + vecBmX*(dFirstOffset);
		ddistBetween = ddistBetween - (dFirstOffset *2);
	}
	
	//ptBmHoriBase.vis();
	Beam bmSoffit;
	bmSoffit.dbCreate(ptBmHoriBase, vecBmX, -vecBmZ,-_ZW , ddistBetween, dBmHoriWidth,dBmHoriHei ,1, 1 ,-1);
	bmSoffit.setColor(nColorHori);
	bmSoffit.setName("soffit");
	bmSoffit.setMaterial("plywood");
	_Map.setEntity("bmSoffit",bmSoffit);
	
	//Nailer Beam
	Beam bmNailer;
	bmNailer.dbCreate(ptBmHoriBase-vecBmZ*(dBmHoriWidth-dBmGTrimWidth) +vecBmX*U(12)+_ZW*dBmHoriHei, vecBmX, -vecBmZ,_ZW, ddistBetween-U(24), dBmGTrimWidth ,dBmGTrimHeight,1,1,1 );
	bmNailer.setColor(nColorHori);
	bmNailer.setName("nailer");
	bmNailer.setMaterial("syp");
	_Map.setEntity("bmNailer",bmNailer);
	
	//Lookouts beams
	double dBmNailerLength = ddistBetween-U(24);
	double dNumLooks = dBmNailerLength / U(24);
	int nNumLooks = dNumLooks;
	
	for(int i=0; i<=nNumLooks; i++)
	{
		//Nailer Beam
		Beam bmLookout;
		bmLookout.dbCreate(ptBmHoriBase+vecBmX*(U(12)+(U(24)*i))+_ZW*dBmHoriHei, vecBmX, -vecBmZ,_ZW, dBmGTrimWidth,dBmHoriWidth-dBmGTrimWidth,dBmGTrimHeight,1,1,1 );
		bmLookout.setColor(nColorHori);
		bmLookout.setName("lookout");
		bmLookout.setMaterial("syp");
		_Map.setEntity("bmLookout_"+i,bmLookout);
	}
		
	_Map.setInt("nNumLooks_",nNumLooks+1);
	
	//Last lookout
	Beam bmLastLookout;
	bmLastLookout.dbCreate(ptBmHoriBase+vecBmX*(ddistBetween-U(13.5))+_ZW*dBmHoriHei, vecBmX, -vecBmZ,_ZW, dBmGTrimWidth,dBmHoriWidth-dBmGTrimWidth,dBmGTrimHeight,1,1,1 );
	bmLastLookout.setColor(nColorHori);
	bmLastLookout.setName("lookout");
	bmLastLookout.setMaterial("syp");
	_Map.setEntity("bmLookout_"+(nNumLooks+1),bmLastLookout);


}
else //Angled
{
	nType = FALSE;
	
	_Map.setInt("nType", nType);
	
	if(vy.dotProduct(vecBmX) < 0)
	{
		vecBmX =  -vecBmX ;
		vecBmX.normalize();
		//_Pt0 = arPtGrips[1];
		arPtGrips.swap(0,1);
		vecBmX.vis(arPtGrips[1]);
	}

	PLine plRoof = eroofPl.plEnvelope();
	Point3d ptVert [] = plRoof.vertexPoints(TRUE); 

	Point3d ptCent;
	ptCent.setToAverage(ptVert);
	ptCent.vis();

	Vector3d vecToCen = (ptCent - arPtGrips[1]);
	vecToCen.normalize();
	vecToCen.vis(arPtGrips[1]);
	
	if(vx.dotProduct(vecToCen)>0)
	{
		vecBmZ = vecBmX.crossProduct(vz);
	
	}
	else
	{
		vecBmZ = vecBmX.crossProduct(-vz);
	}
	
	vecBmZ.normalize();
	vecBmZ.vis(arPtGrips[1]);
	_Map.setVector3d("vecBmZ",vecBmZ);

	double dFascia= 0;
	if(!nYesNoRake)
	{
		dFascia = dBmRakeWidth;
	}
	
	//Create Fascia
	Beam bmFascia;
	bmFascia.dbCreate(arPtGrips[0]- vecBmX*ddistBetween*.25, vecBmX, -vz, vecBmZ, ddistBetween+ ddistBetween*.5, dBmVerWidth, dBmVerHei ,1, 1 ,1);
	bmFascia.setColor(nColorVer);
	bmFascia.setMaterial("wp s4s");
	bmFascia.setName("fascia");
	_Map.setEntity("bmFascia",bmFascia);

	//Create Soffit
	Beam bmSoffit;
	//bmSoffit.dbCreate(arPtGrips[0]- vecBmX*ddistBetween*.25-vz*dBmRakeHeight + vecBmZ*(dBmVerHei+dFascia), vecBmX, -vz,-vecBmZ , ddistBetween+ ddistBetween*.5, dBmHoriHei, dBmHoriWidth,1, -1 ,-1);
	bmSoffit.dbCreate(arPtGrips[0]- vecBmX*ddistBetween*.25-vz*(dBmGTrimHeight+ dBmHoriHei  )+ vecBmZ*(dBmVerHei+dFascia), vecBmX, -vz,-vecBmZ , ddistBetween+ ddistBetween*.5, dBmHoriHei, dBmHoriWidth,1, -1 ,-1);
	bmSoffit.setColor(nColorHori);
	bmSoffit.setMaterial("plywood");
	bmSoffit.setName("soffit");
	_Map.setEntity("bmSoffit",bmSoffit);
	
	arPtGrips[1].vis(1);

	//------------
	double dBmNailerLength = ddistBetween;
	double dNumLooks = dBmNailerLength / U(17);
	int nNumLooks = dNumLooks;
	
	for(int i=0; i<=nNumLooks; i++)
	{
		//Nailer Beam
		Beam bmLookout;
		//bmLookout.dbCreate(arPtGrips[1]+vecBmZ*(dBmVerHei + dBmRakeWidth)-_ZW*(dBmRakeHeight-dBmHoriHei*.5)-vecBmX*(i*U(17)), vecBmX, vecBmZ,vz, dBmGTrimWidth, dBmHoriWidth ,dBmGTrimHeight,-1,1,1 );
		//bmLookout.dbCreate(arPtGrips[1]+vecBmZ*(dBmVerHei + dBmRakeWidth)-vz*(dBmRakeHeight-dBmHoriHei)-vecBmX*((i*U(17))+dBmGTrimWidth*2), vecBmX, vecBmZ,vz, dBmGTrimWidth, dBmHoriWidth ,dBmGTrimHeight,-1,1,1 );
		bmLookout.dbCreate(arPtGrips[1]+vecBmZ*(dBmVerHei + dBmRakeWidth)-vz*(dBmGTrimHeight)-vecBmX*((i*U(17))+dBmGTrimWidth*2), vecBmX, vecBmZ,vz, dBmGTrimWidth, dBmHoriWidth ,dBmGTrimHeight,-1,1,1 );
		bmLookout.setColor(nColorHori);
		bmLookout.setName("lookout");
		bmLookout.setMaterial("syp");
		_Map.setEntity("bmLookout_"+i,bmLookout);
	}
	
	_Map.setInt("nNumLooks_",nNumLooks);
	
	//-----------------------------
	
	
	//Create Rake
	Beam bmRake;
	if(!nYesNoRake)
	{
		bmRake.dbCreate(arPtGrips[0]- vecBmX*ddistBetween*.25+vecBmZ*dBmVerHei, vecBmX, -vz, vecBmZ, ddistBetween+ ddistBetween*.5, dBmRakeHeight, dBmRakeWidth,1, 1 ,1);
		bmRake.setColor(nColorHori);
		bmRake.setMaterial("syp");
		bmRake.setName("rake");
		_Map.setEntity("bmRake",bmRake);
		
	}
	
	//Create gable trim
	Beam bmGTrim;
	//bmGTrim.dbCreate(arPtGrips[0]- vecBmX*ddistBetween*.25 -vz*dBmVerWidth + vecBmZ*(dFascia + dBmVerHei + dBmHoriWidth*.75 ), vecBmX, -vz, vecBmZ, ddistBetween+ ddistBetween*.5, dBmGTrimHeight,dBmGTrimWidth ,1, 1 ,1);
	//bmGTrim.dbCreate(arPtGrips[0]- vecBmX*ddistBetween*.25 -vz*dBmRakeHeight + vecBmZ*(dFascia + dBmVerHei + dBmHoriWidth-U(1.5)- dBmGTrimWidth), vecBmX, -vz, vecBmZ, ddistBetween+ ddistBetween*.5, dBmGTrimHeight,dBmGTrimWidth ,1, 1 ,1);
	bmGTrim.dbCreate(arPtGrips[0]- vecBmX*ddistBetween*.25 -vz*(dBmGTrimHeight + dBmHoriHei)+ vecBmZ*(dFascia + dBmVerHei + dBmHoriWidth-U(1.5)- dBmGTrimWidth), vecBmX, -vz, vecBmZ, ddistBetween+ ddistBetween*.5, dBmGTrimHeight,dBmGTrimWidth ,1, 1 ,1);
	bmGTrim.setColor(nColorVer);
	bmGTrim.setMaterial("wp");
	bmGTrim.setName("gable trim");
	_Map.setEntity("bmGTrim",bmGTrim);

	
	//Strech beams to extreme points	
	Vector3d vecOut1 = vx.crossProduct(_ZW);
	vecOut1.normalize();
	
	vecOut1.vis(arPtGrips[1]);
	_Map.setVector3d("vecOut1",vecOut1);
	//Cut ct1 (arPtGrips[0]+vy*dFirstOffset, vecOut1);
	Cut ct1 (arPtGrips[0], vecOut1);
	bmFascia.addToolStatic(ct1,_kStretchOnInsert);
	bmSoffit.addToolStatic(ct1,_kStretchOnInsert);
	bmRake.addToolStatic(ct1,_kStretchOnInsert);
	bmGTrim.addToolStatic(ct1,_kStretchOnInsert);

	Vector3d vecOut2 = _ZW.crossProduct(vx);
	vecOut2.normalize();
	//vecOut2.vis(arPtGrips[0]+vy*ddistBetween);
	vecOut2.vis(arPtGrips[1]);

	//Cut ct2 (arPtGrips[1]+vy*ddistBetween, vecOut2);
	Cut ct2 (arPtGrips[1], vecOut2);
	bmFascia.addToolStatic(ct2,_kStretchOnInsert);
	bmSoffit.addToolStatic(ct2,_kStretchOnInsert);
	bmRake.addToolStatic(ct2,_kStretchOnInsert);
	bmGTrim.addToolStatic(ct2,_kStretchOnInsert);

}

_Map.setDouble("dBmVerWidth", dBmVerWidth);
_Map.setDouble("dBmHoriWidth", dBmHoriWidth );
_Map.setDouble("dBmVerHei", dBmVerHei);
_Map.setDouble("dBmHoriHei", dBmHoriHei);
_Map.setDouble("dBmRakeHeight", dBmRakeHeight);
_Map.setPoint3d("_Pt0", _Pt0);
_Map.setPoint3d("arPtGrips[1]", arPtGrips[1]);
_Map.setVector3d("vz",vz);

//Draw display
Display disp(-1);

LineSeg lnDraw (arPtGrips[0],arPtGrips[1]);
Point3d ptDraw = lnDraw.ptMid();

PLine plDisp (vecBmZ);
plDisp.addVertex(ptDraw);
plDisp.addVertex(ptDraw +_ZW*U(1));
plDisp.addVertex(ptDraw);
plDisp.addVertex(ptDraw -_ZW*U(1));
plDisp.addVertex(ptDraw);
plDisp.addVertex(ptDraw -vecBmZ*U(1));
plDisp.addVertex(ptDraw);
plDisp.addVertex(ptDraw +vecBmZ*U(1));

disp.draw(plDisp);


//eraseInstance();




#End
#BeginThumbnail






#End
