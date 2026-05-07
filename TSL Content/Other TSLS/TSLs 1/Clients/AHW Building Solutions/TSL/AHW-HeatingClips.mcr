#Version 7
#BeginDescription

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
String arSYesNo[] = {T("Yes"), T("No")};
int arNYesNo[] = {_kYes, _kNo};
PropString sSwitchDirection(0, arSYesNo, T("Switch direction of clips"),1);
int nSwitchDirection = arNYesNo[arSYesNo.find(sSwitchDirection,1)];

PropDouble dDistBetweenClips(0, U(300), T("Distance between clips"));

if( _bOnInsert ){
	_Entity.append(getEntPLine(T("Select the polyline to position clips on")));
	
	// the constructor of PrEntity requires a type of entity. Here we use Element()
	PrEntity ssE("\nSelect a set of elements",Element());
	if (ssE.go()) { // let the prompt class do its job, only one run
		Entity ents[0]; // the PrEntity will return a list of entities, and not elements
		ents = ssE.set(); 

		for (int i=0; i<ents.length(); i++) {
			Element el = (Element)ents[i]; // cast the entity to a element    
			_Element.append(el);
		}
	}
	
	showDialogOnce("|_Default|");
	return;
}

if( _Entity.length() == 0 ){
	eraseInstance();
	return;
}

Display dp(1);

Element arEl[0];
Beam arBm[0];
Sheet arSh[0];
CoordSys csEl;

EntPLine arEntPLine[0];
Entity arEnt[0];

for( int i=0;i<_Entity.length();i++ ){
	Element el = (Element)_Entity[i];
	EntPLine epl = (EntPLine)_Entity[i];
	
//	Point3d arP[] = epl.gripPoints();
	
//	PLine p;
//	for( int j=0;j<arP.length();j++ )
//		p.addVertex(arP[j]);
		
//	dp.draw(p);
	
	if( el.bIsValid() ){
		if( arEl.length() == 0 ){
			assignToElementFloorGroup(el);
			csEl = el.coordSys();
		}
		arEl.append(el);
		arBm.append(el.beam());
		arSh.append(el.sheet());
	}
	else if( epl.bIsValid() ){
		arEntPLine.append(epl);
	}
	else{
		arEnt.append(_Entity[i]);
	}	
}

if( arEntPLine.length() == 0 ){
	eraseInstance();
	return;
}
EntPLine entPLine = arEntPLine[0];
Point3d arPtPl[] = entPLine.gripPoints();

if( arPtPl.length() == 0 ){
	return;
}
//Pt0 is start of pipes
_Pt0 = arPtPl[0];
//dp.draw(scriptName(), _Pt0, _XW, _YW, 0, 0);

//Coordsys of pipes
CoordSys csPipes(_Pt0, csEl.vecY(), csEl.vecX(), -csEl.vecZ());
if( nSwitchDirection ){
	csPipes = CoordSys(_Pt0, -csEl.vecY(), csEl.vecX(), csEl.vecZ());
}
csPipes.vecX().vis(_Pt0, 1);
csPipes.vecY().vis(_Pt0, 3);
csPipes.vecZ().vis(_Pt0, 150);

//Sizes of clips
double dWClip = U(15);
double dHClip = U(30);

//Find points for clips and store some additional information related to these points
Point3d arPtClip[0];
Vector3d arVXClip[0];

int bPreviousLineSegWasArc = FALSE;
int bArcIsFullArc = TRUE;
int nMainDirection = 1;

for( int i=0;i<(arPtPl.length() - 1);i++ ){
	Point3d ptThis = arPtPl[i];
	Point3d ptNext = arPtPl[i+1];
	

	
	PLine pl(ptThis, ptNext);
	pl.vis();
	
	Vector3d vXLineSeg(ptNext - ptThis);
	double dLLineSeg = vXLineSeg.length();
	vXLineSeg.normalize();
	Vector3d vYLineSeg = csPipes.vecZ().crossProduct(vXLineSeg);
	
	//Next clip
	Vector3d vxNextClip = vYLineSeg;
	if( i<(arPtPl.length() - 2) ){
		Vector3d vyNextClip = (arPtPl[i+2] - ptNext);
		vyNextClip.normalize();
		vxNextClip = csPipes.vecZ().crossProduct(vXLineSeg);
	}
		
	//Previous clip vecX
	Vector3d vxPreviousClip = vYLineSeg;
	if( arVXClip.length() > 0 ){
		vxPreviousClip = arVXClip[arVXClip.length() - 1];
	}`
	
	int bLineSegIsArc = FALSE;
	
	double dDX = csPipes.vecX().dotProduct(ptNext - ptThis);
	double dDY = csPipes.vecY().dotProduct(ptNext - ptThis);

	if( dDY < U(-1) ){
//		nMainDirection = -1;
	}

	if( dLLineSeg < U(500) && (abs(dDX) > U(1) || abs(dDY) > U(1)) ){
		bLineSegIsArc = TRUE;
	}
	
	if( bLineSegIsArc ){
		if( abs(1 - abs(dDX/dDY)) > U(0.1) ){
			bArcIsFullArc = FALSE;
		}
		else{
			bArcIsFullArc = TRUE;
		}

		if( !bPreviousLineSegWasArc ){
			if( bArcIsFullArc ){
				arVXClip.append(-vxPreviousClip);//-vYLineSeg.rotateBy(atan(dDY/dDX), nMainDirection * -csPipes.vecZ()));
				arPtClip.append(ptThis - arVXClip[arVXClip.length() - 1].crossProduct(csPipes.vecZ()) * dWClip);
				bPreviousLineSegWasArc = TRUE;
		
				arVXClip.append(vYLineSeg.rotateBy(atan(dDY/dDX), nMainDirection * csPipes.vecZ()));
				arPtClip.append(ptNext - arVXClip[arVXClip.length() - 1].crossProduct(csPipes.vecZ()) * .5 * dWClip);
			}
		}
		else{
			if( bArcIsFullArc ){
				arVXClip.append(-vYLineSeg.rotateBy(atan(dDY/dDX), nMainDirection * -csPipes.vecZ()));
				arPtClip.append(ptNext);// + arVXClip[arVXClip.length() - 1].crossProduct(csPipes.vecZ()) * dWClip);
			}
			else{
				
			}
		}
	}
	else{
		if( bPreviousLineSegWasArc ){
			bPreviousLineSegWasArc = FALSE;
			bArcIsFullArc = TRUE;
		}
			
		int nIndex = 1;
		
		Point3d pt = ptThis;
		arPtClip.append(pt);
		arVXClip.append(vYLineSeg);

		while( (vXLineSeg.dotProduct(ptNext - pt) - (dDistBetweenClips + dWClip)) > 0 ){
			pt = ptThis + vXLineSeg * nIndex * dDistBetweenClips;
			
			arPtClip.append(pt);
			arVXClip.append(vYLineSeg);

			nIndex++;
		}

		arPtClip.append(ptNext - vXLineSeg * dWClip);
		arVXClip.append(vYLineSeg);
	}
}

for( int i=0;i<arPtClip.length();i++ ){
	Point3d ptClip = arPtClip[i];
	Vector3d vXClip = arVXClip[i];
	Vector3d vYClip = csPipes.vecZ().crossProduct(vXClip);
	
	PLine plClip(csPipes.vecZ());
	plClip.addVertex( ptClip - vXClip * .5 * dHClip );
	plClip.addVertex( ptClip - vXClip * .5 * dHClip - vYClip * dWClip );
	plClip.addVertex( ptClip + vXClip * .5 * dHClip - vYClip * dWClip );
	plClip.addVertex( ptClip + vXClip * .5 * dHClip);
	plClip.addVertex( ptClip - vXClip * .5 * dHClip );
	plClip.addVertex( ptClip - vXClip * .25 * dHClip - vYClip * .5 * dWClip);
	plClip.addVertex( ptClip - vXClip * .5 * dHClip - vYClip * dWClip );
	
	dp.draw(plClip);
	
}

#End
#BeginThumbnail

#End
