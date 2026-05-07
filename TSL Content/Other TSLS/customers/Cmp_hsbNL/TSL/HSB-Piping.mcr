#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
17.05.2010  -  version 1.02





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
/// <summary Lang=en>
/// This creates piping in an element
/// </summary>

/// <insert>
/// Select a pline and element(s)
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.02" date="17.05.2010"></version>

/// <history>
/// 1.00 - 20.07.2005 - 	Pilot version
/// 1.01 - 27.04.2010 -  Height can be specified (insert in plan view); projection of pline enhanced; multiple elements supported
/// 1.02 - 17.05.2010 -  Assign to elements
/// </history>

//Script uses mm
Unit(1,"mm");

//Properties
PropDouble dDiam(0,U(32),"Diameter");

String arSSide[] = {T("Front"), T("Center"), T("Back")};
int arNSide[] = {1, 0, -1};
PropString sSide(0, arSSide, T("Side"),1);
int nSide = arNSide[ arSSide.find(sSide,1) ];

PropDouble dHeight(1, U(1500), T("|Height of piping|"));
dHeight.setDescription(T("|Height is only used when the tsl is applied in plan-view.|") +TN("|All points of the PLine are projected to the specified height|"));


//Insert
if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	showDialog();
	
	_Entity.append(getEntPLine("Select a poly line"));
	
	PrEntity ssE(T("|Select element(s)|"), Element());
	if( ssE.go() ){
		Element arEl[] = ssE.elementSet();
		_Element.setLength(0);
		if( arEl.length() > 1 ){
			Element el0 = arEl[0];
			_Element.append(el0);
			
			for( int i=1;i<arEl.length();i++ ){
				Element el = arEl[i];
				
				if( !el.vecZ().isParallelTo(el0.vecZ()) )
					continue;
				
				if( abs(el0.vecZ().dotProduct(el.ptOrg() - el0.ptOrg())) > U(1) )
					continue;
				
				_Element.append(el);
			}
		}
		else{	
			_Element.append(arEl);
		}
	}
	reportMessage(_Element.length() + T("| elements used.|"));
	
	return;
}

//Check if there are at least 2 entities selected
if( _Entity.length()<2 ){
	eraseInstance();
	return;
}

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

for( int e=0;e<_Element.length();e++ ){
	//Get the element
	Element el = _Element[e];
	//Set _Pt0 to el.ptOrg()
	
	_ThisInst.assignToElementGroup(el, false, 0, 'T');
	
	//Usefull set of vectors
	Vector3d vx = el.vecX();
	Vector3d vy = el.vecY();
	Vector3d vz = el.vecZ();
	double d = el.dPosZOutlineFront();
	_Pt0 = el.ptOrg();
	
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);
	
	if( e==0 && _ZU.isParallelTo(vy) ){
		Plane pnZEl(_Pt0, vz);
		pLine.projectPointsToPlane(pnZEl, vz);

		Plane pnZU(_PtW + _ZU * dHeight, _ZU);
		pLine.projectPointsToPlane(pnZU, _ZU);
		entPl.setPLine(pLine);
	}
	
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
	if( e==0 ){
		double dHZn0 = el.zone(0).dH();
		Point3d ptEl( (ptOrgZn0 - vz * ( 0.5 * dHZn0 - nSide * (0.5 * (dHZn0 - dDiam)) )) );
		Point3d ptPl( pLine.ptStart() );
		Vector3d vTransformBy( vz * vz.dotProduct( ptEl - ptPl ) );
		entPl.transformBy(vTransformBy);
		pLine = entPl.getPLine();
	}
	
	//Points of pline
	Point3d arPtPLine[] = pLine.vertexPoints(TRUE);
	
	if( arPtPLine.length()==0 ){reportWarning("No points found in polyline"); return;}
	Point3d ptPrev = arPtPLine[0];
	
	Display dp(-1);
	
	for( int i=1;i<arPtPLine.length();i++ ){
		Point3d ptThis = arPtPLine[i];
		
		Drill drill(ptPrev, ptThis, 0.5*dDiam);
		
		Body bdDrill = drill.cuttingBody();
	
		for( int i=0;i<arBm.length();i++ ){
			Beam bm = arBm[i];
			Body bdBm = bm.realBody();
			if( bdBm.hasIntersection(bdDrill) ){
				int bIntersectionFound = bdBm.intersectWith(bdDrill);
				dp.draw(bdBm);
			}
		}
	
		int nNrOfBeamsDrilled = drill.addMeToGenBeamsIntersect(arBm);
		
		ptPrev = ptThis;
	}
	
	Group grpEl = el.elementGroup();
	Group grpPl = grpEl.namePart(0)+"\\Piping\\"+grpEl.namePart(2);
	grpPl.dbCreate();
	grpPl.addEntity(_ThisInst, false, 0, 'T');
	if( e==0 )
		grpPl.addEntity(entPl, true);
	else
		grpPl.addEntity(entPl, false);
}






#End
#BeginThumbnail






#End
