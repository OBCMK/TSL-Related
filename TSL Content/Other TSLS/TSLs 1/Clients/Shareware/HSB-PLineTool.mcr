#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
03.02.2010  -  version 1.0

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
/// <summary Lang=en>
/// Tsl to add tooling to a gate
/// </summary>

/// <insert>
/// Select a gate and a pline.
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.00" date="03.02.2010"></version>

/// <history>
/// AS - 1.00 - 03.02.2010	- Pilot version
/// </hsitory>

String arSTool[] = {T("|Cut|"), T("|Rounded end|")};
PropString sTool(0, arSTool, T("|Tool|"));

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	if( _kExecuteKey == "" )
		showDialog();
	
	_Entity.append(getTslInst(T("|Select a gate|")));
	_Entity.append(getEntPLine(T("|Select a pline as tool|")));
	
	return;	
}

int nToolingIndex = arSTool.find(sTool);

Display dpTool(1);

TslInst tslGate;
EntPLine entPlTool;

for( int i=0;i<_Entity.length();i++ ){
	Entity ent = _Entity[i];
	TslInst tsl = (TslInst)ent;
	if( tsl.bIsValid() && tsl.scriptName() == "HSB-Gate" ){
		tslGate = tsl;
		continue;
	}
	EntPLine entPLine = (EntPLine)ent;
	if( entPLine.bIsValid() )
		entPlTool = entPLine;
}

if( !(tslGate.bIsValid() && entPlTool.bIsValid()) ){
	reportMessage(TN("|Gate of tool-polyLine are not found!|"));
	eraseInstance();
	return;
}

Map mapGate = tslGate.map();
Point3d ptGate = tslGate.gripPoint(0);
Point3d ptGateEnd = tslGate.gripPoint(1);

Vector3d vxGate(ptGateEnd - ptGate);
vxGate.normalize();
Vector3d vyGate = _ZW;
Vector3d vzGate = vxGate.crossProduct(vyGate);
CoordSys csGate(ptGate, vxGate, vyGate, vzGate);
_Pt0 = ptGate;

Plane pnGate(ptGate, vzGate);

PLine plTool = entPlTool.getPLine();
plTool.projectPointsToPlane(pnGate, vzGate);

dpTool.draw(plTool);

Beam arBm[] = tslGate.beam();
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	//TODO apply filters on beam array
	
	Plane pnBm(bm.ptCen(), vxGate);
	Point3d arPtTool[] = plTool.intersectPoints(pnBm);
	pnBm.vis();
	for( int j=0;j<arPtTool.length();j++ ){
		Point3d ptTool = arPtTool[j];
		
		if( nToolingIndex == 0 ){
			Cut ct(ptTool, vyGate);
			bm.addTool(ct, _kStretchOnInsert);
		}
		else if( nToolingIndex == 1 ){
			Cut ct(ptTool, vyGate);
			bm.addTool(ct, _kStretchOnInsert);

			PLine plCut(vzGate);
			double dBmW = bm.dD(vxGate);
			Point3d ptToolLeft = ptTool - vxGate * .5 * dBmW - vyGate * .5 * dBmW;
			Point3d ptToolRight = ptToolLeft + vxGate * dBmW;
			plCut.addVertex(ptToolLeft);
			plCut.addVertex(ptToolRight, -1);
			plCut.addVertex(ptToolRight + vxGate * U(5));			
			plCut.addVertex(ptToolLeft - vxGate * U(5), 3);
			
			plCut.vis(3);
			FreeProfile fp(plCut, ptToolLeft);//- vxGate * .25 * dBmW - vyGate * .25 * dBmW);
			bm.addTool(fp);
		}
	}
}
	
setDependencyOnEntity(tslGate);

#End
#BeginThumbnail

#End
