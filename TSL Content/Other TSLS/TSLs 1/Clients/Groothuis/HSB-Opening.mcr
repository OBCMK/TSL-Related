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
// Automatically saved contents for tsl
// Date & time: 17 January 2008 12:26:26

PropDouble dBmW(0, U(50), T("Beam width"));
PropDouble dBmH(1, U(100), T("Beam height"));

 
if( _bOnInsert ){
	_Element.append(getElement("Select an element"));
	PrEntity ssE(T("Select a set of PLines"), EntPLine());
	if( ssE.go() ){
		Entity arEnt[] = ssE.set();
		for( int i=0;i<arEnt.length();i++ ){
			if( arEnt[i].bIsKindOf(EntPLine()) ){
				_Entity.append(arEnt[i]);
			}
		}
	}
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

//Add recalc trigger
String sAddPLine = T("Add PLine");  	
addRecalcTrigger(_kContext, sAddPLine );  	
if ( _kExecuteKey == sAddPLine ) {  	
	_Entity.append(getEntPLine("Select a pline"));  	
}  	

Element el = _Element[0];
//Coordsys of element
CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();
_Pt0 = csEl.ptOrg();

//Beams of element
Beam arBm[] = el.beam();

//Assign tsl to element
assignToElementGroup(el);

//Display diagonal
Display dp(2);
dp.draw(el.segmentMinMax());

//TSL-dbCreate argumenst
String strScriptName;
Vector3d vecUcsX(1,0,0);  	
Vector3d vecUcsY(0,1,0);  	

Element lstElements[0];  	
Point3d lstPoints[0];  	

int lstPropInt[0];  	
double lstPropDouble[0];  	
String lstPropString[0];  	

if( _bOnElementConstructed ){
	for( int e=0;e<_Entity.length();e++ ){
		Entity ent = _Entity[e];
		if( el.handle() != ent.element().handle() )continue;
		
		if( !ent.bIsKindOf(EntPLine()) )continue;
		EntPLine entPLine = (EntPLine)ent;
		PLine pLine = entPLine.getPLine();
		//Project pline to element
		double dHZn0 = el.zone(0).dH();
		Point3d ptEl(el.ptOrg() - vz * 0.5 * dHZn0);
		Point3d ptPl(pLine.ptStart());
		Vector3d vTransformBy(vz * vz.dotProduct( ptEl - ptPl ));
		entPLine.transformBy(vTransformBy);
		pLine.projectPointsToPlane(Plane(ptEl, vz),vz);

		//Color
		int nColor = entPLine.color();
		
		//Array of newly created beams
		Beam arNewBm[0];

		//All vertices of PLine
		Point3d arPtPl[] = pLine.vertexPoints(FALSE);
		for( int i=1;i<arPtPl.length();i++ ){
			Point3d ptPrev = arPtPl[i-1];	
			Point3d ptThis = arPtPl[i];	
		
			Vector3d vxLn(ptThis - ptPrev);
			double dLength = vxLn.length();
			vxLn.normalize();
			Vector3d vzLn = vz;
			Vector3d vyLn = vzLn.crossProduct(vxLn);
	 		
			Beam bm;
			bm.dbCreate(ptPrev, vxLn, vyLn, vzLn, dLength, dBmW, dBmH, 1, 0, 0);		
			bm.assignToElementGroup(el, TRUE, 0, 'Z');
			bm.setExtrProfile(String(nColor));
			bm.setColor(nColor);
			bm.setBeamCode("K");
			arNewBm.append(bm);
		}
		
		if( arNewBm.length() == 1 ){
			//Attach tsl to left and right with first beam which can be used to make a T-Connection
			strScriptName = "HSB-Opening T-Connection";
			
			Beam bmNew = arNewBm[0];
			Line lnBmNew(bmNew.ptCen(), bmNew.vecX());
			Beam bmLeft;
			Beam bmRight;
			double dLeft;
			double dRight;
			int bLeftSet = FALSE;
			int bRightSet = FALSE;
			for( int i=0;i<arBm.length();i++ ){
				Beam bm = arBm[i];
				//Check if there is intersection possible
				if( bm.vecX().isParallelTo(bmNew.vecX()) )continue;
				//Extreme points of beam
				Point3d ptMin = bm.ptCen() - bm.vecX() * .5 * bm.realBody().lengthInDirection(bm.vecX());
				Point3d ptMax = bm.ptCen() + bm.vecX() * .5 * bm.realBody().lengthInDirection(bm.vecX());
				
				//Find intersection
				Plane pnBm(bm.ptCen(), vz.crossProduct(bm.vecX()));
				Point3d ptIntersect = lnBmNew.intersect(pnBm,0);
				
				//Check if it is a valid intersection
				if( (bm.vecX().dotProduct(ptIntersect - ptMin) * bm.vecX().dotProduct(ptIntersect - ptMax)) > 0 )continue;
				
				double dDist = bmNew.vecX().dotProduct(ptIntersect - bmNew.ptCen());
				if( dDist<0 ){
					//left
					if( !bLeftSet ){
						bLeftSet = TRUE;
						dLeft = abs(dDist);
						bmLeft = bm;
					}
					else{
						if( abs(dDist) < dLeft ){
							dLeft = abs(dDist);
							bmLeft = bm;
						}
					}
				}
				else{
					//right
					if( !bRightSet ){
						bRightSet = TRUE;
						dRight = dDist;
						bmRight = bm;
					}
					else{
						if( dDist < dRight ){
							dRight = dDist;
							bmRight = bm;
						}
					}
				}
			}
			
			Beam lstBeams[] = {bmNew, bmLeft};
			TslInst tslLeft;
			tslLeft.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
			
			lstBeams[1] = bmRight;
			TslInst tslRight;
			tslRight.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
		}
		else{
			strScriptName = "HSB-Opening Mitre-Connection";

			for( int i=0;i<arNewBm.length();i++ ){
				Beam bmThis = arNewBm[i];
				Beam bmNext;
				if( i<(arNewBm.length() - 1) ){
					bmNext = arNewBm[i + 1];
				}
				else{
					bmNext = arNewBm[0];
				}
				if( bmThis.vecX().isParallelTo(bmNext.vecX()) )continue;
				
				Beam lstBeams[] = {bmThis, bmNext};
				TslInst tsl;
				tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
			}
		}
	}
}


#End
#BeginThumbnail


#End
