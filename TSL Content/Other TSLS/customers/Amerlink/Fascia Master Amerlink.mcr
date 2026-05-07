#Version 7
#BeginDescription
v: 1.0 initial version. Date: 24/Nov/2006 Author: Alberto Jena (aj@hsb-cad.com)

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
Unit (1,"inch");

PropDouble dFirstOffset (0, U(2), T("First Offset of Horizontal Beam"));
PropDouble dBmHoriHei (1, U(1), T("Heigth Horizontal Beam"));
PropDouble dBmHoriWidth (2, U(6), T("Width Horizontal Beam"));

PropDouble dBmVerHei (3, U(1), T("Width Vertical Beam"));
PropDouble dBmVerWidth (4, U(9), T("Heigth Vertical Beam"));
PropInt nColorHori (0, 32, T("Color of Horizontal Beam"));
PropInt nColorVer (1, 32, T("Color of Vetical Beam"));

PropString strMaterial (0,"" , T("Beams Material"));
PropString strName (1, "", T("Beams Name"));


/////////////////////////////////
if (_bOnInsert) 
{
	
	showDialogOnce();
	//_Pt0=getPoint("Select Point");
	PrEntity ssE("Select the roof planes ",ERoofPlane());
	if (ssE.go()) { // let the prompt class do its job, only one run
		Entity ents[0];
		ents = ssE.set(); 
		for (int i=0; i<ents.length(); i++) {
			ERoofPlane roofpl = (ERoofPlane) ents[i];
			_Entity.append(roofpl);
		}
	}
	return;
}

ERoofPlane roofPl[0];


for (int i=0; i<_Entity.length(); i++)
{
	ERoofPlane roofPlaneTop = (ERoofPlane)_Entity[i];
	if (roofPlaneTop.bIsValid())
	{
		roofPl.append(roofPlaneTop);
	}
}
/////////////////////////////////

if(roofPl.length()==0)
{
	reportMessage("\n Wrong number of roof");
	eraseInstance();
	return;
}

double dTolerance=0.1;

CoordSys cs = roofPl[0].coordSys();
Vector3d vX=cs.vecX();

PLine plOutRoof[0];
for (int i=0; i<roofPl.length(); i++)
{
	plOutRoof.append(roofPl[i].plEnvelope());
}

int ncolor=1;
LineSeg lsCom[0];
LineSeg lsAll[0];

ERoofPlane roofAll[0];

for (int i=0; i<plOutRoof.length(); i++)
{
	Point3d ptExtremeA[] = plOutRoof[i].vertexPoints(FALSE);
	for ( int o=0; o<ptExtremeA.length()-1; o++)
	{
		lsAll.append(LineSeg(ptExtremeA[o], ptExtremeA[o+1]));
		roofAll.append(roofPl[i]);
	}
}


for (int i=0; i<plOutRoof.length()-1; i++)
{
	Point3d ptExtremeA[] = plOutRoof[i].vertexPoints(FALSE);

	//_Pt0=ptExtremeA[0];
	for (int j=i+1; j<plOutRoof.length(); j++)
	{
		Point3d ptExtremeB[] = plOutRoof[j].vertexPoints(FALSE);
		for (int m=0; m<ptExtremeA.length()-1; m++)
		{
			for (int n=0; n<ptExtremeB.length()-1; n++)
			{
				if (((ptExtremeA[m]-ptExtremeB[n]).length()<dTolerance && (ptExtremeA[m+1]-ptExtremeB[n+1]).length()<dTolerance)
				|| ((ptExtremeA[m]-ptExtremeB[n+1]).length()<dTolerance && (ptExtremeA[m+1]-ptExtremeB[n]).length()<dTolerance))
				{
					LineSeg ls (ptExtremeA[m], ptExtremeA[m+1]);
					int nFlag = TRUE;
					for (int k=0; k<lsCom.length(); k++)
					{
						if ((lsCom[k].ptMid()-ls.ptMid()).length()<dTolerance)
						{
							nFlag=FALSE;
							break;
						}
					}
					if (nFlag)
						lsCom.append(ls);
				}
			}
		}
	}
}

for ( int i=0; i<lsCom.length(); i++)
{
	for ( int j=0; j<lsAll.length(); j++)
	{
		if ((lsCom[i].ptMid()-lsAll[j].ptMid()).length()<dTolerance)
		{
			lsAll.removeAt(j);
			roofAll.removeAt(j);
			j--;
		}
	}
}

//Parameters that are needed toclone the TSL
TslInst tsl;
String sScriptName;
Vector3d vecUcsX = _XW;
Vector3d vecUcsY = _YW;
Entity lstEnts[0];
Beam lstBeams[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

sScriptName = "Fascia Horizontal and Angle"; // name of the script
lstPropDouble.append(dFirstOffset);
lstPropDouble.append(dBmHoriHei);
lstPropDouble.append(dBmHoriWidth);
lstPropDouble.append(dBmVerHei);
lstPropDouble.append(dBmVerWidth);

lstPropInt.append(nColorHori);
lstPropInt.append(nColorVer);

lstPropString.append(strMaterial);
lstPropString.append(strName);

for ( int j=0; j<lsAll.length(); j++)
{
	lsAll[j].vis(5);
	lstEnts.setLength(0);
	lstPoints.setLength(0);
	lstEnts.append(roofAll[j]);
	lstPoints.append(lsAll[j].ptStart()+_ZW*(500));
	lstPoints.append(lsAll[j].ptStart());
	lstPoints.append(lsAll[j].ptEnd());
	tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
}

eraseInstance();
return;

#End
#BeginThumbnail


#End
