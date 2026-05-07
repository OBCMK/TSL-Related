#Version 7
#BeginDescription
Last modified: as@hsb-cad.com
15.05.2009: v1.4


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2007 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Alberto Jena(aj@hsb-cad.com)
* date: 30.10.2007
* version 1.0: Initial version
* Created by: Anno Sportel(as@hsb-cad.com)
* date: 18.12.2007
* version 1.1: Repositioned a bracket: 
*					if (abs(vecAux.dotProduct(vx))<0.01) //Top or Bottom
*							instead of
*					if (abs(vecAux.dotProduct(vx)<0.01)) //Top or Bottom
*				Also changed:
*					for (int i=0; i<vCoorSys.length()-i; i++)
*							into
*					for (int i=0; i<vCoorSys.length()-1; i++)
* date: 19.12.2007
* version 1.2: Change sorting of dimlines
* date: 06.02.2008
* version 1.3: Add offset as a property
* date: 15.05.2009
* version 1.4: Dimension the klossen,, if available
*
*/

U(1,"mm");

PropString sDimStyle(0, _DimStyles, T("Dimstyle"), 13);
PropDouble dOffset(0, U(300), T("Offset"));

if (_bOnInsert) {
	if (insertCycleCount()>1) { eraseInstance(); return; }
	
	EntPLine pl1 = getEntPLine(T("|Selecteer het metselwerk|"));
	EntPLine pl2 = getEntPLine(T("Selecteer de goot|"));
	_Entity.append(pl1);
	_Entity.append(pl2);

	// the constructor of PrEntity requires a type of entity. This could be Beam(), Sip(), GenBeam(),...  	

	PrEntity ssE(TN("|Selecteer de ringbalken|"),EntPLine ());  	
	Entity entsPL[0];
	if( ssE.go() ){
		entsPL = ssE.set();
	}

	for (int i=0; i<entsPL.length(); i++) {  	
		EntPLine entPL = (EntPLine)entsPL[i]; // cast the entity to a beam  	
		if (entPL.bIsValid())
			_Entity.append(entPL);
	} 
	
	ssE = PrEntity(TN("|Selecteer de lijnen voor de klossen|"),EntPLine ());  	
	entsPL.setLength(0);
	if( ssE.go() ){
		entsPL = ssE.set();
	}

	for (int i=0; i<entsPL.length(); i++) {  	
		EntPLine entPL = (EntPLine)entsPL[i]; // cast the entity to a beam  	
		if (entPL.bIsValid())
			_Entity.append(entPL);
	}

	PrEntity ssETSL(TN("|Selecteer de hartlijn(en)|"), TslInst());
	Entity ents[0];
	if( ssETSL.go() ){
		ents= ssETSL.set();
	}
	
	for (int i=0; i<ents.length(); i++) {  	
		TslInst tsl = (TslInst)ents[i]; // cast the entity to a beam  	
		if (tsl.bIsValid())
			_Entity.append(tsl);
	}  	
	return;  	
}

Entity entTSL[0];
Entity entEntPL[0];

for (int i=0; i<_Entity.length(); i++)
{
	EntPLine entPL= (EntPLine) _Entity[i];
	if (entPL.bIsValid())
	{
		entEntPL.append(_Entity[i]);
		setDependencyOnEntity(_Entity[i]);
	}
	else
	{
		TslInst tsl = (TslInst)_Entity[i];
		if (tsl.bIsValid())
		{
			entTSL.append(_Entity[i]);
			setDependencyOnEntity(_Entity[i]);
		}
	}
}

int nColor[0];
PLine plToDim[0];

PLine plRing[0];

PLine arPlKlos[0];
for (int i=2; i<entEntPL.length(); i++) {  	
	EntPLine entPL = (EntPLine)entEntPL[i]; // cast the entity to a entpline  	
	if (entPL.bIsValid())
	{
		int nColorPLine = entPL.color();
		PLine pl = entPL.getPLine();
		if( nColorPLine == 3 ){
			arPlKlos.append(pl);
			continue;
		}
		
		nColor.append(nColorPLine);
		plRing.append(pl);
	}
}

if (plRing.length()==0)
{
	reportMessage(T("The RingBalk line is not valid"));
	eraseInstance();
	return;
}
plToDim.append(plRing);

PLine plGoot;
Point3d ptArGoot[0];
Point3d ptCenPLGoot;

EntPLine entPLGoot = (EntPLine) entEntPL[1]; // cast the entity to a entpline  	
if (entPLGoot.bIsValid())
{
	plGoot= entPLGoot.getPLine();
	nColor.append(entPLGoot.color());
}
else
{
	reportMessage(T("The Goot line is not valid"));
	eraseInstance();
	return;
}

ptArGoot=plGoot.vertexPoints(TRUE);
ptCenPLGoot.setToAverage(ptArGoot);
plToDim.append(plGoot);

PLine plMetselwerk;
Point3d ptArMetselwerk[0];
Point3d ptCenPLMetselwerk;

EntPLine entPLMet = (EntPLine) entEntPL[0]; // cast the entity to a entpline  	
if (entPLMet.bIsValid())
{
	//setDependencyOnEntity(entPLMet);
	plMetselwerk= entPLMet.getPLine();
	nColor.append(entPLMet.color());
}
else
{
	reportMessage(T("The Metselwerk line is not valid"));
	eraseInstance();
	return;
}
ptArMetselwerk=plMetselwerk.vertexPoints(TRUE);
ptCenPLMetselwerk.setToAverage(ptArMetselwerk);
plToDim.append(plMetselwerk);

Vector3d vCoorSys[0];

for (int e=0; e<entTSL.length(); e++)
{
	TslInst tsl = (TslInst)entTSL[e];  	
	if (!tsl.bIsValid())
		continue;
	
	Map mp= tsl.map();
	if (mp.hasVector3d("vLine"))
		vCoorSys.append(mp.getVector3d("vLine"));
}

//set vectors
Vector3d vx = _XW;
Vector3d vy = _YW;
Vector3d vz = _ZW;

int nFlag=FALSE;
if (vCoorSys.length()>1)
{
	for (int i=0; i<vCoorSys.length()-1; i++)
	{
		if (vCoorSys[i].dotProduct(vCoorSys[i+1])<0.01)
		{
			nFlag=TRUE;
			if (abs(vCoorSys[i].dotProduct(vx))>abs(vCoorSys[i+1].dotProduct(vx)))
			{
				vx=vCoorSys[i];
			}
			else
			{
				vx=vCoorSys[i+1];
			}
			break;
		}
	}
}
else
{
	reportMessage(T("You need 2 or more Hartlijn"));
	eraseInstance();
	return;
}

if (nFlag==FALSE)
{
	reportMessage(T("The Hartlijn are not perpendicular"));
	eraseInstance();
	return;	
}

if(vx.dotProduct(_XW)<0)
	vx=-vx;

vy=vz.crossProduct(vx);

vx.vis(ptCenPLMetselwerk, 1);
vy.vis(ptCenPLMetselwerk, 3);
vz.vis(ptCenPLMetselwerk, 150);

Line lnX(ptCenPLMetselwerk, vx);
Line lnY(ptCenPLMetselwerk, vy);

Point3d arPtRBX[] = lnX.orderPoints(ptArMetselwerk);
Point3d arPtRBY[] = lnY.orderPoints(ptArMetselwerk);


Point3d ptRBLeft = arPtRBX[0];									
Point3d ptRBFront = arPtRBY[0];									
Point3d ptRBRight = arPtRBX[arPtRBX.length() - 1];		
Point3d ptRBTop = arPtRBY[arPtRBY.length() - 1];		


Line lnTop (arPtRBY[arPtRBY.length()-1], vx);
Line lnBottom (arPtRBY[0], vx);

Line lnLeft (arPtRBX[0], vy);
Line lnRight (arPtRBX[arPtRBX.length()-1], vy);

Point3d ptTopLeft=lnTop.closestPointTo(lnLeft);
Point3d ptTopRight=lnTop.closestPointTo(lnRight);
Point3d ptBottomLeft=lnBottom.closestPointTo(lnLeft);
Point3d ptBottomRight=lnBottom.closestPointTo(lnRight);

Point3d ptCenter = LineSeg (ptTopLeft, ptBottomRight).ptMid();
_Pt0=ptCenter;

ptTopLeft.vis(2);
ptTopRight.vis(2);
ptBottomLeft.vis(2);
ptBottomRight.vis(2);
ptCenter.vis(1);

Element elArTop[0];
Vector3d vDirectionTop[0];
Point3d ptOrigenTop[0];
Point3d ptCenterELTop[0];

Element elArBottom[0];
Vector3d vDirectionBottom[0];
Point3d ptOrigenBottom[0];
Point3d ptCenterELBottom[0];

Element elArLeft[0];
Vector3d vDirectionLeft[0];
Point3d ptOrigenLeft[0];
Point3d ptCenterELLeft[0];

Element elArRight[0];
Vector3d vDirectionRight[0];
Point3d ptOrigenRight[0];
Point3d ptCenterELRight[0];

Point3d ptDimTop[0];
Point3d ptDimBottom[0];
Point3d ptDimLeft[0];
Point3d ptDimRight[0];


Point3d ptRefDimVer[0];
Point3d ptRefDimHor[0];

Vector3d vecRefVer[0];
Vector3d vecRefHor[0];

Point3d ptRefKlos;

for (int e=0; e<entTSL.length(); e++)
{  	
	TslInst tsl = (TslInst) entTSL[e];  	
	if (!tsl.bIsValid())
		continue;
	
	setDependencyOnEntity(tsl);
	
	Map mp= tsl.map();
	
	Vector3d vecAux=mp.getVector3d("vLine");
	vCoorSys.append(vecAux);
	if (abs(vecAux.dotProduct(vx))>0.99)
	{
		ptRefDimVer.append(tsl.ptOrg());
		vecRefVer.append(vecAux);
		vecAux.vis(tsl.ptOrg(), 2);
	}
	else
	{
		Point3d ptTsl = tsl.ptOrg();
		
		if( arPlKlos.length() > 1 ){
			if( (vx.dotProduct(ptTsl - arPlKlos[0].ptStart()) * vx.dotProduct(ptTsl - arPlKlos[1].ptStart())) < 0 ){
				ptRefKlos = ptTsl;
			}
		}
		ptRefDimHor.append(ptTsl);
		vecRefHor.append(vecAux);
		vecAux.vis(tsl.ptOrg(), 3);
	}
	
	for( int i=0;i<mp.length();i++ ){
		if( mp.hasEntity(i) ){
			Entity ent = mp.getEntity(i);
			Element el = (Element)ent;
			if( el.bIsValid() ){
				if (abs(el.vecX().dotProduct(vecAux))>0.99)
				{
					Point3d ptBaseLine=tsl.ptOrg();

					PLine plOut=el.plOutlineWall();
					Point3d ptVertex[]=plOut.vertexPoints(TRUE);
					Point3d ptCenEl;
					ptCenEl.setToAverage(ptVertex);
					if (abs(vecAux.dotProduct(vx))<0.01) //Top or Bottom
					{
						if (vy.dotProduct(ptCenEl-ptCenter)>0) //Top
						{
							for (int j=0; j<ptVertex.length(); j++)
							{
								if (vy.dotProduct(ptVertex[j]-ptCenEl)>0)
								{
									ptDimTop.append(ptVertex[j]);
									vDirectionTop.append(vecAux);
									ptOrigenTop.append(ptBaseLine);
									elArTop.append(el);
									ptCenterELTop.append(ptCenEl);
								}
							}
						}
						else // Bottom
						{
							for (int j=0; j<ptVertex.length(); j++)
							{
								if (-vy.dotProduct(ptVertex[j]-ptCenEl)>0)
								{
									ptDimBottom.append(ptVertex[j]);
									vDirectionBottom.append(vecAux);
									ptOrigenBottom.append(ptBaseLine);
									elArBottom.append(el);
									ptCenterELBottom.append(ptCenEl);
								}
							}
						}
						
					}
					else // Left Or Right
					{
						if (vx.dotProduct(ptCenEl-ptCenter)>0) //Right
						{
							for (int j=0; j<ptVertex.length(); j++)
							{
								if (vx.dotProduct(ptVertex[j]-ptCenEl)>0)
								{
									ptDimRight.append(ptVertex[j]);
									vDirectionRight.append(vecAux);
									ptOrigenRight.append(ptBaseLine);
									elArRight.append(el);
									ptCenterELRight.append(ptCenEl);
								}
							}
						}
						else // Left
						{
							for (int j=0; j<ptVertex.length(); j++)
							{
								if (-vx.dotProduct(ptVertex[j]-ptCenEl)>0)
								{
									ptDimLeft.append(ptVertex[j]);
									vDirectionLeft.append(vecAux);
									ptOrigenLeft.append(ptBaseLine);
									elArLeft.append(el);
									ptCenterELLeft.append(ptCenEl);
								}
							}
						}
					}
				}
			}
		}
	}
}

Point3d ptSort;
Vector3d vSort;
Element elSort;
for(int s1=1;s1<ptDimLeft.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		int bSort = abs(vy.dotProduct(ptOrigenLeft[s11]-ptDimLeft[s11])) < abs(vy.dotProduct(ptOrigenLeft[s2]-ptDimLeft[s2]));
		if( bSort ){
			ptSort = ptDimLeft[s2];			ptDimLeft[s2] = ptDimLeft[s11];					ptDimLeft[s11] = ptSort;
			
			vSort = vDirectionLeft[s2];		vDirectionLeft[s2] = vDirectionLeft[s11];			vDirectionLeft[s11] = vSort;
			ptSort = ptOrigenLeft[s2];			ptOrigenLeft[s2] = ptOrigenLeft[s11];			ptOrigenLeft[s11] = ptSort;
			elSort = elArLeft[s2];				elArLeft[s2] = elArLeft[s11];						elArLeft[s11] = elSort;
			ptSort = ptCenterELLeft[s2];		ptCenterELLeft[s2] = ptCenterELLeft[s11];		ptCenterELLeft[s11] = ptSort;
			
			s11=s2;
		}
	}
}

//for (int i=0; i<ptDimLeft.length()-1; i++)
//	for (int j=i+1; j<ptDimLeft.length(); j++)
//		if ((ptOrigenLeft[i]-ptDimLeft[i]).length()>(ptOrigenLeft[j]-ptDimLeft[j]).length())
//		{
//			Point3d ptDimLeftAux=ptDimLeft[i];
//			Vector3d vDirectionLeftAux=vDirectionLeft[i];
//			Point3d ptOrigenLeftAux=ptOrigenLeft[i];
//			Element elArLeftAux=elArLeft[i];
//			Point3d ptCenterELLeftAux=ptCenterELLeft[i];
//			ptDimLeft[i]=ptDimLeft[j];
//			vDirectionLeft[i]=vDirectionLeft[j];
//			ptOrigenLeft[i]=ptOrigenLeft[j];
//			elArLeft[i]=elArLeft[j];
//			ptCenterELLeft[i]=ptCenterELLeft[j];
//			ptDimLeft[j]=ptDimLeftAux;
//			vDirectionLeft[j]=vDirectionLeftAux;
//			ptOrigenLeft[j]=ptOrigenLeftAux;
//			elArLeft[j]=elArLeftAux;
//			ptCenterELLeft[j]=ptCenterELLeftAux;
//		}

for(int s1=1;s1<ptDimRight.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		int bSort = abs(vy.dotProduct(ptOrigenRight[s11]-ptDimRight[s11])) < abs(vy.dotProduct(ptOrigenRight[s2]-ptDimRight[s2]));
		if( bSort ){
			ptSort = ptDimRight[s2];			ptDimRight[s2] = ptDimRight[s11];				ptDimRight[s11] = ptSort;
			
			vSort = vDirectionRight[s2];		vDirectionRight[s2] = vDirectionRight[s11];		vDirectionRight[s11] = vSort;
			ptSort = ptOrigenRight[s2];		ptOrigenRight[s2] = ptOrigenRight[s11];			ptOrigenRight[s11] = ptSort;
			elSort = elArRight[s2];				elArRight[s2] = elArRight[s11];					elArRight[s11] = elSort;
			ptSort = ptCenterELRight[s2];		ptCenterELRight[s2] = ptCenterELRight[s11];	ptCenterELRight[s11] = ptSort;
			
			s11=s2;
		}
	}
}
	
//for (int i=0; i<ptDimRight.length()-1; i++)
//	for (int j=i+1; j<ptDimRight.length(); j++)
//		if ((ptOrigenRight[i]-ptDimRight[i]).length()>(ptOrigenRight[j]-ptDimRight[j]).length())
//		{
//			Point3d ptDimRightAux=ptDimRight[i];
//			Vector3d vDirectionRightAux=vDirectionRight[i];
//			Point3d ptOrigenRightAux=ptOrigenRight[i];
//			Element elArRightAux=elArRight[i];
//			Point3d ptCenterELRightAux=ptCenterELRight[i];
//			ptDimRight[i]=ptDimRight[j];
//			vDirectionRight[i]=vDirectionRight[j];
//			ptOrigenRight[i]=ptOrigenRight[j];
//			elArRight[i]=elArRight[j];
//			ptCenterELRight[i]=ptCenterELRight[j];
//			ptDimRight[j]=ptDimRightAux;
//			vDirectionRight[j]=vDirectionRightAux;
//			ptOrigenRight[j]=ptOrigenRightAux;
//			elArRight[j]=elArRightAux;
//			ptCenterELRight[j]=ptCenterELRightAux;
//		}

for(int s1=1;s1<ptDimTop.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		int bSort = abs(vx.dotProduct(ptOrigenTop[s11]-ptDimTop[s11])) < abs(vx.dotProduct(ptOrigenTop[s2]-ptDimTop[s2]));
		if( bSort ){
			ptSort = ptDimTop[s2];			ptDimTop[s2] = ptDimTop[s11];					ptDimTop[s11] = ptSort;
			
			vSort = vDirectionTop[s2];			vDirectionTop[s2] = vDirectionTop[s11];			vDirectionTop[s11] = vSort;
			ptSort = ptOrigenTop[s2];			ptOrigenTop[s2] = ptOrigenTop[s11];			ptOrigenTop[s11] = ptSort;
			elSort = elArTop[s2];				elArTop[s2] = elArTop[s11];						elArTop[s11] = elSort;
			ptSort = ptCenterELTop[s2];		ptCenterELTop[s2] = ptCenterELTop[s11];		ptCenterELTop[s11] = ptSort;
			
			s11=s2;
		}
	}
}

//for (int i=0; i<ptDimTop.length()-1; i++)
//	for (int j=i+1; j<ptDimTop.length(); j++)
//		if ((ptOrigenTop[i]-ptDimTop[i]).length()>(ptOrigenTop[j]-ptDimTop[j]).length())
//		{
//			Point3d ptDimTopAux=ptDimTop[i];
//			Vector3d vDirectionTopAux=vDirectionTop[i];
//			Point3d ptOrigenTopAux=ptOrigenTop[i];
//			Element elArTopAux=elArTop[i];
//			Point3d ptCenterELTopAux=ptCenterELTop[i];
//			ptDimTop[i]=ptDimTop[j];
//			vDirectionTop[i]=vDirectionTop[j];
//			ptOrigenTop[i]=ptOrigenTop[j];
//			elArTop[i]=elArTop[j];
//			ptCenterELTop[i]=ptCenterELTop[j];
//			ptDimTop[j]=ptDimTopAux;
//			vDirectionTop[j]=vDirectionTopAux;
//			ptOrigenTop[j]=ptOrigenTopAux;
//			elArTop[j]=elArTopAux;
//			ptCenterELTop[j]=ptCenterELTopAux;
//		}

for(int s1=1;s1<ptDimBottom.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		int bSort = abs(vx.dotProduct(ptOrigenBottom[s11]-ptDimBottom[s11])) < abs(vx.dotProduct(ptOrigenBottom[s2]-ptDimBottom[s2]));
		if( bSort ){
			ptSort = ptDimBottom[s2];		ptDimBottom[s2] = ptDimBottom[s11];				ptDimBottom[s11] = ptSort;
			
			vSort = vDirectionBottom[s2];		vDirectionBottom[s2] = vDirectionBottom[s11];		vDirectionBottom[s11] = vSort;
			ptSort = ptOrigenBottom[s2];		ptOrigenBottom[s2] = ptOrigenBottom[s11];			ptOrigenBottom[s11] = ptSort;
			elSort = elArBottom[s2];			elArBottom[s2] = elArBottom[s11];					elArBottom[s11] = elSort;
			ptSort = ptCenterELBottom[s2];	ptCenterELBottom[s2] = ptCenterELBottom[s11];	ptCenterELBottom[s11] = ptSort;
			
			s11=s2;
		}
	}
}
	
//for (int i=0; i<ptDimBottom.length()-1; i++)
//	for (int j=i+1; j<ptDimBottom.length(); j++)
//		if ((ptOrigenBottom[i]-ptDimBottom[i]).length()>(ptOrigenBottom[j]-ptDimBottom[j]).length())
//		{
//			Point3d ptDimBottomAux=ptDimBottom[i];
//			Vector3d vDirectionBottomAux=vDirectionBottom[i];
//			Point3d ptOrigenBottomAux=ptOrigenBottom[i];
//			Element elArBottomAux=elArBottom[i];
//			Point3d ptCenterELBottomAux=ptCenterELBottom[i];
//			ptDimBottom[i]=ptDimBottom[j];
//			vDirectionBottom[i]=vDirectionBottom[j];
//			ptOrigenBottom[i]=ptOrigenBottom[j];
//			elArBottom[i]=elArBottom[j];
//			ptCenterELBottom[i]=ptCenterELBottom[j];
//			ptDimBottom[j]=ptDimBottomAux;
//			vDirectionBottom[j]=vDirectionBottomAux;
//			ptOrigenBottom[j]=ptOrigenBottomAux;
//			elArBottom[j]=elArBottomAux;
//			ptCenterELBottom[j]=ptCenterELBottomAux;
//		}

Display dp(-1);
dp.dimStyle(sDimStyle);

//int nOffsetLeft=dOffset;
//int nOffseRight=dOffset;

int nOffsetTopLeft=dOffset;
int nOffsetTopRight=dOffset;
int nOffsetBottomLeft=dOffset;
int nOffsetBottomRight=dOffset;

int nOffsetTop;
int nOffsetBottom;
int nOffsetLeft;
int nOffsetRight;

int nOffset=dOffset;
//TOP
for (int i=0; i<elArTop.length(); i++) {
	if (vx.dotProduct(ptCenterELTop[i]-ptOrigenTop[i])<0) //Left
	{
		Line ln (ptTopLeft+vy*(nOffsetTopLeft), vx);
		Point3d ptLine= ln.closestPointTo(ptOrigenTop[i]);
		DimLine dimLine( ptLine, vx, vy);
		Dim dim(dimLine, ptDimTop[i], ptLine, "<>");
		nOffsetTopLeft+=U(nOffset);
		dp.draw(dim);
		
	}
	else //right
	{
		Line ln (ptTopLeft+vy*(nOffsetTopRight), vx);
		Point3d ptLine= ln.closestPointTo(ptOrigenTop[i]);
		DimLine dimLine( ptLine, vx, vy);
		Dim dim(dimLine, ptDimTop[i], ptLine, "<>");
		nOffsetTopRight+=U(nOffset);
		dp.draw(dim);
	}
}

if (nOffsetTopLeft>nOffsetTopRight)
	nOffsetTop=nOffsetTopLeft;
else
	nOffsetTop=nOffsetTopRight;
	
nOffsetTopLeft=dOffset;
nOffsetTopRight=dOffset;
nOffsetBottomLeft=dOffset;
nOffsetBottomRight=dOffset;
//BOTTOM
for (int i=0; i<elArBottom.length(); i++) {
	if (vx.dotProduct(ptCenterELBottom[i]-ptOrigenBottom[i])<0) //Left
	{
		Line ln (ptBottomLeft-vy*(nOffsetBottomLeft), vx);
		Point3d ptLine= ln.closestPointTo(ptOrigenBottom[i]);
		DimLine dimLine( ptLine, vx, vy);
		Dim dim(dimLine, ptDimBottom[i], ptLine, "<>");
		nOffsetBottomLeft+=U(nOffset);
		dp.draw(dim);
		
	}
	else //right
	{
		Line ln (ptBottomLeft-vy*(nOffsetBottomRight), vx);
		Point3d ptLine= ln.closestPointTo(ptOrigenBottom[i]);
		DimLine dimLine( ptLine, vx, vy);
		Dim dim(dimLine, ptDimBottom[i], ptLine, "<>");
		nOffsetBottomRight+=U(nOffset);
		dp.draw(dim);
	}
}

if (nOffsetBottomLeft>nOffsetBottomRight)
	nOffsetBottom=nOffsetBottomLeft;
else
	nOffsetBottom=nOffsetBottomRight;


nOffsetTopLeft=dOffset;
nOffsetTopRight=dOffset;
nOffsetBottomLeft=dOffset;
nOffsetBottomRight=dOffset;

//LEFT
for (int i=0; i<elArLeft.length(); i++) {
	if (vy.dotProduct(ptCenterELLeft[i]-ptOrigenLeft[i])<0) //Left
	{
		Line ln (ptBottomLeft-vx*(nOffsetBottomLeft), vy);
		Point3d ptLine= ln.closestPointTo(ptOrigenLeft[i]);
		DimLine dimLine( ptLine, vy, -vx);
		Dim dim(dimLine, ptDimLeft[i], ptLine, "<>");
		nOffsetBottomLeft+=U(nOffset);
		dp.draw(dim);
		
	}
	else //right
	{
		Line ln (ptBottomLeft-vx*(nOffsetBottomRight), vy);
		Point3d ptLine= ln.closestPointTo(ptOrigenLeft[i]);
		DimLine dimLine( ptLine, vy, -vx);
		Dim dim(dimLine, ptDimLeft[i], ptLine, "<>");
		nOffsetBottomRight+=U(nOffset);
		dp.draw(dim);
	}
}

if (nOffsetBottomLeft>nOffsetBottomRight)
	nOffsetLeft=nOffsetBottomLeft;
else
	nOffsetLeft=nOffsetBottomRight;

nOffsetTopLeft=dOffset;
nOffsetTopRight=dOffset;
nOffsetBottomLeft=dOffset;
nOffsetBottomRight=dOffset;

//RIGHT
for (int i=0; i<elArRight.length(); i++) {
	if (vy.dotProduct(ptCenterELRight[i]-ptOrigenRight[i])<0) //Left
	{
		Line ln (ptBottomRight+vx*(nOffsetTopLeft), vy);
		Point3d ptLine= ln.closestPointTo(ptOrigenRight[i]);
		DimLine dimLine( ptLine, vy, -vx);
		Dim dim(dimLine, ptDimRight[i], ptLine, "<>");
		nOffsetTopLeft+=U(nOffset);
		dp.draw(dim);
		
	}
	else //right
	{
		Line ln (ptBottomRight+vx*(nOffsetTopRight), vy);
		Point3d ptLine= ln.closestPointTo(ptOrigenRight[i]);
		DimLine dimLine( ptLine, vy, -vx);
		Dim dim(dimLine, ptDimRight[i], ptLine, "<>");
		nOffsetTopRight+=U(nOffset);
		dp.draw(dim);
	}
}

if (nOffsetTopLeft>nOffsetTopRight)
	nOffsetRight=nOffsetTopLeft;
else
	nOffsetRight=nOffsetTopRight;

//Loop for the pLines
for (int e=0; e<plToDim.length(); e++ )
{
	if( e==plToDim.length() - 2 ){
		// Klossen...? if needed
		if( arPlKlos.length() > 1 ){
			Line ln (ptTopLeft+vy*(nOffsetTop), vx);
			Point3d ptLine[0];
			ptRefKlos = ln.closestPointTo(ptRefKlos);
			ptLine.append(ptRefKlos);
			ptLine.append(arPlKlos[0].ptStart());
			ptLine.append(arPlKlos[1].ptStart());
				
			DimLine dimLine( ptLine[0], vx, vy);
		
			if (ptLine.length()>1)
			{
				Dim dim(dimLine, ptLine, "<>", "<>", _kDimDelta);
				nOffsetTop+=U(nOffset);
				dp.color(3);
				dp.draw(dim);
			}
		}
	}
	
	int bIsRing=FALSE;
	if (e<plToDim.length()-2)//Ring Beam
		bIsRing=TRUE;
		
	if (nColor.length()>e)
		dp.color(nColor[e]);
		
	PLine plDim=plToDim[e];
	Point3d ptArExtremes[]=plDim.vertexPoints(TRUE);
	Point3d ptCenPL;
	ptCenPL.setToAverage(ptArExtremes);
	Point3d ptPLTop[0];
	Point3d ptPLBottom[0];
	Point3d ptPLLeft[0];
	Point3d ptPLRight[0];

	for (int i=0; i<ptArExtremes.length(); i++) {
		if (vy.dotProduct(ptArExtremes[i]-ptCenter)>0) //Top
		{
			ptPLTop.append(ptArExtremes[i]);
		}
		else // Bottom
		{
			ptPLBottom.append(ptArExtremes[i]);
		}
		if (vx.dotProduct(ptArExtremes[i]-ptCenter)<0) //Left
		{
			ptPLLeft.append(ptArExtremes[i]);
		}
		else // Right
		{
			ptPLRight.append(ptArExtremes[i]);
		}
	}

	ptPLTop=lnX.orderPoints(ptPLTop);
	ptPLBottom=lnX.orderPoints(ptPLBottom);
	ptPLLeft=lnY.orderPoints(ptPLLeft);
	ptPLRight=lnY.orderPoints(ptPLRight);

	for (int i=0; i<ptPLTop.length()-1; i++) //Remove Duplicates on Top
		if (abs(vx.dotProduct(ptPLTop[i]-ptPLTop[i+1]))<U(1))
			if (vy.dotProduct(ptPLTop[i]-ptPLTop[i+1])>0)
			{
				ptPLTop.removeAt(i+1);
				i--;
			}
			else
			{
				ptPLTop.removeAt(i);
				i--;
			}

	for (int i=0; i<ptPLBottom.length()-1; i++) //Remove Duplicates on Bottom
		if (abs(vx.dotProduct(ptPLBottom[i]-ptPLBottom[i+1]))<U(1))
			if (vy.dotProduct(ptPLBottom[i]-ptPLBottom[i+1])<0)
			{
				ptPLBottom.removeAt(i+1);
				i--;
			}
			else
			{
				ptPLBottom.removeAt(i);
				i--;
			}

	for (int i=0; i<ptPLLeft.length()-1; i++) //Remove Duplicates on Left
		if (abs(vy.dotProduct(ptPLLeft[i]-ptPLLeft[i+1]))<U(1))
			if (vx.dotProduct(ptPLLeft[i]-ptPLLeft[i+1])>0)
			{
				ptPLLeft.removeAt(i);
				i--;
			}
			else
			{
				ptPLLeft.removeAt(i+1);
				i--;
			}

	for (int i=0; i<ptPLRight.length()-1; i++) //Remove Duplicates on Right
		if (abs(vy.dotProduct(ptPLRight[i]-ptPLRight[i+1]))<U(1))
			if (vx.dotProduct(ptPLRight[i]-ptPLRight[i+1])<0)
			{
				ptPLRight.removeAt(i);
				i--;
			}
			else
			{
				ptPLRight.removeAt(i+1);
				i--;
			}
	
	//Display
		
	int nLocHor=-1;
	double dMinDist=U(10000);
	if (bIsRing)
	{
		for (int i=0; i<ptRefDimHor.length(); i++)
		{
			double dDist=abs(vx.dotProduct(ptRefDimHor[i]-ptCenPL));
			if (dDist<dMinDist)
			{
				dMinDist=dDist;
				nLocHor=i;
			}
		}
	}
	if (bIsRing)
	{
		if(abs(vy.dotProduct(vecRefHor[nLocHor]))>0.99)
		{
			if (vy.dotProduct(ptCenPL-ptCenter)>0)
				ptPLBottom.setLength(0);
			else
				ptPLTop.setLength(0);
		}
		else
		{
			if (vx.dotProduct(ptCenPL-ptCenter)>0)
				ptPLLeft.setLength(0);
			else
				ptPLRight.setLength(0);
		}
	}
	
	{
	// TOP
	Line ln (ptTopLeft+vy*(nOffsetTop), vx);
	Point3d ptLine[0];
	if (bIsRing && nLocHor!=-1)
		ptLine.append(ln.closestPointTo(ptRefDimHor[nLocHor]));
	else
		ptLine= ln.projectPoints(ptRefDimHor);
	
	DimLine dimLine( ptLine[0], vx, vy);

	ptLine.append(ptPLTop);
	if (ptLine.length()>1)
	{
		Dim dim(dimLine, ptLine, "<>", "<>", _kDimDelta);
		nOffsetTop+=U(nOffset);	
		dp.draw(dim);
	}
	}
	
	//Bottom
	{
	Line ln (ptBottomLeft-vy*(nOffsetBottom), vx);
	Point3d ptLine[0];
	if (bIsRing && nLocHor!=-1)
		ptLine.append(ln.closestPointTo(ptRefDimHor[nLocHor]));
	else
		ptLine= ln.projectPoints(ptRefDimHor);

	DimLine dimLine( ptLine[0], vx, vy);
	ptLine.append(ptPLBottom);
	if (ptLine.length()>1)
	{
		Dim dim(dimLine, ptLine, "<>", "<>", _kDimDelta);
		nOffsetBottom+=U(nOffset);	
		dp.draw(dim);
	}
	}
	
	
	int nLocVer=-1;
	double dMinDistVer=U(10000);
	if (bIsRing)
	{
		for (int i=0; i<ptRefDimVer.length(); i++)
		{
			double dDist=abs(vx.dotProduct(ptRefDimVer[i]-ptCenPL));
			if (dDist<dMinDistVer)
			{
				dMinDistVer=dDist;
				nLocVer=i;
			}
		}
	}

	//Left
	{
	Line ln (ptTopLeft-vx*(nOffsetLeft), vy);
	Point3d ptLine[0];
	if (bIsRing && nLocVer!=-1)
		ptLine.append(ln.closestPointTo(ptRefDimVer[nLocVer]));
	else
		ptLine= ln.projectPoints(ptRefDimVer);
	
	DimLine dimLine( ptLine[0], vy, -vx);
	ptLine.append(ptPLLeft);
	if (ptLine.length()>1)
	{
		Dim dim(dimLine, ptLine, "<>", "<>", _kDimDelta);
		nOffsetLeft+=U(nOffset);	
		dp.draw(dim);
	}
	}
	
	//Right
	{
	Line ln (ptTopRight+vx*(nOffsetRight), vy);
	Point3d ptLine[0];

	if (bIsRing && nLocVer!=-1)
		ptLine.append(ln.closestPointTo(ptRefDimVer[nLocVer]));
	else
		ptLine= ln.projectPoints(ptRefDimVer);
	
	DimLine dimLine( ptLine[0], vy, -vx);

	ptLine.append(ptPLRight);
	if (ptLine.length()>1)
	{
		Dim dim(dimLine, ptLine, "<>", "<>", _kDimDelta);
		nOffsetRight+=U(nOffset);	
		dp.draw(dim);
	}
	}
}



#End
#BeginThumbnail



#End
