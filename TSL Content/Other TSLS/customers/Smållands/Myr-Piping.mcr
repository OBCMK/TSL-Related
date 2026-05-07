#Version 8
#BeginDescription



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
//Script uses mm
Unit(1,"mm");

//Properties
PropDouble dDiam(0,U(32),"Diameter");

String arSSide[] = {T("Front"), T("Center"), T("Back")};
int arNSide[] = {1, 0, -1};
PropString sSide(0, arSSide, T("Side"),1);
int nSide = arNSide[ arSSide.find(sSide,1) ];

//Insert
if( _bOnInsert ){
	_Entity.append(getEntPLine("Select a poly line"));
	_Element.append(getElement("Select an element"));
	
	return;
}

//Check if there are 2 entities selected
if( _Entity.length()!=2 ){eraseInstance(); return;}

//Get the pline out of the selected entities
PLine pLine;
EntPLine entPl;
for( int i=0;i<_Entity.length();i++ ){
	entPl = (EntPLine)_Entity[i];
	
	if( entPl.bIsKindOf(EntPLine()) ){
		pLine = entPl.getPLine();
		break;
	}
}

setDependencyOnEntity(entPl);

//Get the element
Element el = _Element[0];
//Set _Pt0 to el.ptOrg()

//Usefull set of vectors
Vector3d vx = el.vecX();
Vector3d vy = el.vecY();
Vector3d vz = el.vecZ();
double d = el.dPosZOutlineFront();
_Pt0 = el.ptOrg();

vx.vis(_Pt0,1);
vy.vis(_Pt0,3);
vz.vis(_Pt0,150);

//Collect all beams
Beam arBm[] = el.beam();
int bPtOrgZn0Set = FALSE;
Point3d ptOrgZn0;
Line lnMinZ(el.ptOrg(), -vz);
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	Point3d arPtBm[] = bm.envelopeBody().allVertices();
	
	arPtBm = lnMinZ.orderPoints(arPtBm);
	if( arPtBm.length() > 0 ){
		if( !bPtOrgZn0Set ){
			ptOrgZn0 = arPtBm[0];
		}
		else{
			if( vz.dotProduct(arPtBm[0] - ptOrgZn0) < U(.1) ){
				ptOrgZn0 = arPtBm[0];
			}
		}
	}	
}

//Project pline to element
double dHZn0 = el.zone(0).dH();
Point3d ptEl( (ptOrgZn0 - vz * ( 0.5 * dHZn0 - nSide * (0.5 * (dHZn0 - dDiam)) )) );
Point3d ptPl( pLine.ptStart() );
Vector3d vTransformBy( vz * vz.dotProduct( ptEl - ptPl ) );
entPl.transformBy(vTransformBy);



//Points of pline
Point3d arPtPLine[] = pLine.vertexPoints(TRUE);

if( arPtPLine.length()==0 ){reportWarning("No points found in polyline"); return;}
Point3d ptPrev = arPtPLine[0];

for( int i=1;i<arPtPLine.length();i++ ){
	Point3d ptThis = arPtPLine[i];
	
	Drill drill(ptPrev, ptThis, 0.5*dDiam);
	int nNrOfBeamsDrilled = drill.addMeToGenBeamsIntersect(arBm);
	
	ptPrev = ptThis;
}

Group grpEl = el.elementGroup();
Group grpPl = grpEl.namePart(0)+"\\Piping\\"+grpEl.namePart(2);
grpPl.dbCreate();
grpPl.addEntity(entPl, TRUE);




#End
#BeginThumbnail



#End
