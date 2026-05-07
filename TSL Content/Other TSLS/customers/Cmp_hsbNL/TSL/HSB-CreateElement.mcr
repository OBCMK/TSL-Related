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
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2005 by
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
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 051103
* Change: First revision
*
*/

Unit(1,"mm");
double dEps = U(0.1);


//-----------------------------------------------------------------------------------------------------------------------
//                                                                Properties

PropString sElName(0,"",T("Element name"));


//-----------------------------------------------------------------------------------------------------------------------
//                                                                  Insert

if( _bOnInsert ){
	PrEntity ssE("Select a set of beams", Beam());
	
	if( ssE.go() ){
		_Beam.append( ssE.beamSet() );
		reportMessage(_Beam.length() + T(" beams selected"));
	}
	int nNrOfBeams = _Beam.length();
	while( _Beam.length() == nNrOfBeams ){
		_Beam.append(getBeam(T("Select beam for element main direction")));
	}
	
	_Pt0 = getPoint(T("Select a point on top of the element."));
	
	showDialogOnce();
}


//-----------------------------------------------------------------------------------------------------------------------
//                                          Check if current group is set at the right level

if( _Beam.length() == 0 ){eraseInstance(); return;}

Group grpCurrent = _kCurrentGroup;
if( _bOnInsert ){
	if( grpCurrent.namePart(0) == ""){
		reportError("No current group selected.");
	}
	else if( grpCurrent.namePart(1) == "" || grpCurrent.namePart(2) != "" ){
		reportError("Set group current at floor level.");
	}
	else{
		reportMessage("Element is added to " + grpCurrent.name());
	}
	
	return;
}

Group grpNew = grpCurrent.name() + "\\" + sElName;


//-----------------------------------------------------------------------------------------------------------------------
//                                                 Add selected beams to local array arBm

Beam arBm[0];
Vector3d vBeamMainDirection;
for( int i=0;i<_Beam.length();i++ ){
	if( i==(_Beam.length()-1) ){
		vBeamMainDirection = _Beam[i].vecX();
		if( vBeamMainDirection.dotProduct(_Pt0 - _Beam[i].ptCen()) < 0 ){
			vBeamMainDirection = -vBeamMainDirection;
		}
	}
	arBm.append(_Beam[i]);
}


//-----------------------------------------------------------------------------------------------------------------------
//      Create bodies of beams, project vertexpoints to plane and add those points to an array

Body bdEl;
for(int i=0;i<arBm.length();i++){
	Beam bm = arBm[i];
	bdEl.addPart(bm.envelopeBody());
}
_Pt0 = bdEl.ptCen();

PlaneProfile ppEl = bdEl.extractContactFaceInPlane( Plane(_Pt0, _ZU), U(1000) );
PLine arPlEl[] = ppEl.allRings();
int arBIsOpening[] = ppEl.ringIsOpening();

Point3d arPtPl[0];
for(int i=0;i<arPlEl.length();i++){
	PLine pl = arPlEl[i];
	if( !arBIsOpening[i] ){
		arPtPl.append(pl.vertexPoints(TRUE));
	}
}

//-----------------------------------------------------------------------------------------------------------------------
//                                                    Create convex surrounding pLine

Vector3d vx = _XW; vx.vis(_Pt0,1);
Vector3d vy = _YW; vy.vis(_Pt0,3);

int bMinXSet = FALSE;
double dMinX;
Point3d arPtMinX[0];
int arNSeq[0];
int arNIndex[0];
for( int i=0;i<arPtPl.length();i++ ){
	Point3d pt = arPtPl[i];
	pt.vis();
	double dDist = vx.dotProduct( pt - _PtW );
	if( !bMinXSet ){
		bMinXSet = TRUE;
		dMinX = dDist;
		arPtMinX.append(pt);
		arNIndex.append(i);
	}
	else{
		
		if( (dMinX - dDist)>dEps ){
			dMinX = dDist;
			arPtMinX.setLength(0);
			arPtMinX.append(pt);
			arNIndex.setLength(0);
			arNIndex.append(i);
		}
		if( abs(dMinX - dDist)<dEps ){
			arPtMinX.append(pt);
			arNIndex.append(i);
		}
	}
		
	arNSeq.append(-1);
}
int nIndex;

int bMinYSet = FALSE;
double dMinY;
Point3d ptMinXMinY;
for( int i=0;i<arPtMinX.length();i++ ){
	Point3d pt = arPtMinX[i];
	double dDist = vy.dotProduct( pt - _PtW );
	if (!bMinYSet ){
		bMinYSet = TRUE;
		dMinY = dDist;
		ptMinXMinY = pt;
		nIndex = arNIndex[i];
	}
	else{
		if( (dMinY-dDist) > dEps ){
			dMinY = dDist;
			ptMinXMinY = pt;
			nIndex = arNIndex[i];
		}
	}
}

if( arNSeq.length() <= nIndex )return;
int nSeq = 0;
arNSeq[nIndex] = nSeq;

PLine plEl;
plEl.addVertex(ptMinXMinY);
Vector3d vRef(ptMinXMinY - (ptMinXMinY + vy * U(10)) );
vRef.normalize();
int bEndIsFound = FALSE;
int i = nIndex;
while( !bEndIsFound ){
	Point3d pt = arPtPl[i];
	vRef.vis(pt, 2);
	int nNext;
	int bAtanMinSet = FALSE;
	double dAtanMin;
	for( int j=0;j<arPtPl.length();j++ ){
		if( arNSeq[j] > 0 || j==i)continue;
		Point3d ptAngle = arPtPl[j];
		Vector3d vTo(ptAngle - pt);
		vTo.normalize();
		vTo.vis(pt,j);
		
		double dDeltaX = (_ZW.crossProduct(vRef)).dotProduct(vTo);
		double dDeltaY = vRef.dotProduct(vTo);
		double dAtan = atan(dDeltaX, dDeltaY);
		if( dAtan < 0 )reportNotice("\nAngle = "+dAtan);
				
		if( !bAtanMinSet ){
			bAtanMinSet = TRUE;
			dAtanMin = dAtan;
			nNext = j;
		}
		else{
			if( dAtan < dAtanMin ){
				dAtanMin = dAtan;
				nNext = j;
			}
		}	
	}
	pt.vis();
	arPtPl[nNext].vis(3);

	Point3d ptNext = arPtPl[nNext];
	vRef = Vector3d(ptNext - pt);
	vRef.vis( ptNext, 110);
	if( arNSeq[nNext] == 0 ){
		//End is found.
		bEndIsFound = TRUE;
		plEl.close();		
	}
	else{
		nSeq++;
		arNSeq[nNext] = nSeq;
		i = nNext;
		plEl.addVertex(ptNext);
	}
}

ElementRoof elNew;
elNew.dbCreate(grpNew, plEl);
elNew.setVecY(vBeamMainDirection);

Group grpEl[] = elNew.groups();
if( grpEl.length() == 0 ){eraseInstance(); return;}

for(int i=0;i<arBm.length();i++){
	Beam bm = arBm[i];
	for( int j=0;j<grpEl.length();j++){
		if( grpEl[j].namePart(2) != "" ){
			grpEl[j].addEntity(bm, TRUE, 0, 'Z');
		}
	}
}
eraseEntity();



#End
#BeginThumbnail





#End
