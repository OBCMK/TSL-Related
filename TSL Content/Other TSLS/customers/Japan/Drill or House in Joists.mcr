#Version 7
#BeginDescription
V: 1.0, Author: Roberto Hallo, rh@hsb-cad.com; Date: 2006/Oct/23
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
//Script uses mm
Unit(1,"mm");

//Properties
String strDrillHouse[]= {T("Drill"), T("House")};
PropString strDisplay (0,strDrillHouse, T("Drill or House"), 0);
int bDisplay  = strDisplay == T("Drill");

PropDouble radius (0,U(20),T("Drill Radius"));
PropDouble prDelta (1,U(0), T("Delta from Joist"));
PropDouble dHouseW (2,U(80),T("House Width"));
PropDouble dHouseH (3,U(60),T("House Height"));

String strHouseTorB[]= {T("Top"), T("Bottom")};
PropString strToporBot (1,strHouseTorB, T("House at Top or Bottom"), 0);
int bToporBot  = strToporBot == T("Top");

//Insert
if( _bOnInsert ){
	_Entity.append(getEntPLine(T("Select a poly line")));
	PrEntity ssE(T("Select a set of beams"),Beam());
	if( ssE.go() ) {
	_Beam = ssE.beamSet();
	}

	showDialog();
	return;
}//end bOnInsert

double dBmH = _Beam[0].dD(_ZW);
	
	if(bDisplay == 1)
	{
		if((radius*2) > (dBmH/3))
		{
			reportNotice(T("The Diameter of the Drill must be smaller than the 1/3 of the Beam Height"));
			eraseInstance();
			return;
		}
				
	}
	else
	{
		if(dHouseW > (dBmH/2))
		{
			reportNotice(T("The Width of the House must be smaller than the 1/2 of the Beam Height"));
			eraseInstance();
			return;
		}
		if(dHouseH > (dBmH/6))
		{
			reportNotice(T("The Height of the Hosue must be smaller than the 1/6 of the Beam Height"));
			eraseInstance();
			return;
		}		
	}

//Get the pline out of the selected entities
PLine pLine;
EntPLine entPLine;
for( int i=0; i<_Entity.length(); i++ ){
	entPLine = (EntPLine)_Entity[i];
	
	if( entPLine.bIsKindOf(EntPLine()) ){
		pLine = entPLine.getPLine();
		break;
	}
}

Element el = _Beam[0].element();

//Set _Pt0 to el.ptOrg()
_Pt0 = el.ptOrg();

Vector3d vx=el.vecX();
Vector3d vy=el.vecY();
Vector3d vz=el.vecZ();

vx.vis(_Pt0);
vy.vis(_Pt0);
vz.vis(_Pt0);

//Move entPLine to center of beams
//double dBmH = _Beam[0].dD(_ZW);
//Point3d ptEl = el.ptOrg() -vz * 0.5 * el.zone(0).dH();
Point3d ptEl = el.ptOrg() -_ZW * 0.5 * el.zone(0).dH();
ptEl.vis();

if(bDisplay == 1)
{
	ptEl = ptEl+_ZW*(prDelta);
	Point3d ptPl = pLine.ptStart();
	Vector3d vTransform( _ZW * _ZW.dotProduct(ptEl - ptPl) );
	entPLine.transformBy(vTransform);

	Point3d pLineVertex[]=pLine.vertexPoints(TRUE);

	for (int i=0; i<(pLineVertex.length()-1); i++)
	{
		Drill drl (pLineVertex[i],pLineVertex[i+1],radius);
		drl.addMeToGenBeamsIntersect(_Beam);
	}
}
else
{
	Point3d ptPl = pLine.ptStart();
	Vector3d vTransform( _ZW * _ZW.dotProduct(ptEl - ptPl) );
	entPLine.transformBy(vTransform);
	
	Point3d pLineVertex[]=pLine.vertexPoints(TRUE);
	
	if(bToporBot ==1)
	{
		for (int i=0; i<(pLineVertex.length()-1); i++)
		{
			Vector3d vX (pLineVertex[i+1]-pLineVertex[i]);
			vX.normalize();
			Vector3d vY = vX.crossProduct(vz);
			vY.normalize();
			vY.vis(pLineVertex[i]);
			vX.vis(pLineVertex[i]);
			double ddist = (pLineVertex[i+1] - pLineVertex[i]).length();
			BeamCut bmHouse (pLineVertex[i]+vz*(dBmH*.5)- vz*dHouseH, vX, vY,vz, ddist, dHouseW, dHouseH,1,0,1);
			bmHouse.addMeToGenBeamsIntersect(_Beam);
			
		}

	}
	else
	{
		for (int i=0; i<(pLineVertex.length()-1); i++)
		{
			Vector3d vX (pLineVertex[i+1]-pLineVertex[i]);
			vX.normalize();
			Vector3d vY = vX.crossProduct(vz);
			vY.normalize();
			vY.vis(pLineVertex[i]);
			vX.vis(pLineVertex[i]);
			double ddist = (pLineVertex[i+1] - pLineVertex[i]).length();
			BeamCut bmHouse (pLineVertex[i]-vz*(dBmH*.5)+ vz*dHouseH , vX, vY,vz, ddist, dHouseW, dHouseH,1,0,-1);
			bmHouse.cuttingBody().vis();
			bmHouse.addMeToGenBeamsIntersect(_Beam);
		}
	}
}

Display disp (7);
disp.draw(pLine);

#End
#BeginThumbnail

#End
