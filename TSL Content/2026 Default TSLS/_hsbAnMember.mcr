#Version 8
#BeginDescription



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm");

if (_bOnInsert) {
	_Entity.append(getTslInst(T("|Select start node|")));
	_Entity.append(getTslInst(T("|Select end node|")));
	return;
}

PropInt pIndex(1,-1,T("|Member_Index|"));
PropString pHandle(0,"",T("|Handle|"));

String arTypes[] = {T("|Normal beam|"),T("|Rigid|")};
PropString pType(1,arTypes,T("|Member_Type|"));

String arConstraints[] = {T("|Constrained|"),T("|Hinged|")};
PropString pConstraintStart(2,arConstraints,T("|Start_Constraint|"));
PropString pConstraintEnd(3,arConstraints,T("|End_Constraint|"));

double dSize = U(50);

if (_Entity.length()<2) {
	reportMessage("Member removed: insufficient nodes");
	eraseInstance();
	return;
}

TslInst nodeStart = (TslInst)_Entity[0];
TslInst nodeEnd = (TslInst)_Entity[1];
if (!nodeStart.bIsValid() || !nodeEnd.bIsValid()) {
	reportMessage("Member removed: insufficient nodes");
	eraseInstance();
	return;
}

setDependencyOnEntity(nodeStart);
setDependencyOnEntity(nodeEnd);

// check groups during first execution
if (_bOnDbCreated) {
	// add to special group
	Group arGrps[] = _ThisInst.groups();
	if (arGrps.length()==0) {
		Group grp("aa");
		arGrps.append(grp);
	}
	for (int g=0; g<arGrps.length(); g++) {
		Group grp = arGrps[g];
		grp.setNamePart(0,"AM");
		grp.addEntity(_ThisInst);
	}
}

Point3d ptStart = nodeStart.ptOrg();
Point3d ptEnd = nodeEnd.ptOrg();
_Pt0 = ptStart;
ptStart.vis(1);
ptEnd.vis(2);

if (_XU.length()<0.1) {
	_XU = _XW;
	_YU = Vector3d(0,1,0);
	_ZU = _ZW;
}

Display dp(-1);

_Pt0.vis();
_YU.vis(_Pt0);
if (_bOnDebug) {
	dp.draw(scriptName(),_Pt0,_XU,_YU,1,1);
}

Body bd(ptStart, ptEnd, dSize/2);
dp.draw(bd);




#End
#BeginThumbnail



#End
