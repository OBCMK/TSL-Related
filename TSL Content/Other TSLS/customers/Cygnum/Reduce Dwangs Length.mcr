#Version 7
#BeginDescription
v: 1.3 Bugfix Date: 26/Jun/2007  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.2 Bugfix Date: 25/Jun/2007  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.1 Add Id 53334 & Bugfix Date: 12/Jun/2007  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.0 Round the values Date: 23/April/2007  Author: Alberto Jena (aj@hsb-cad.com)





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
//Id of the beams that are going to be used
String arHsbId[] = {"12","53334","4113","9999"};//these timber ids will not appear in the dim lineType

Unit (1,"mm");

//Properties

PropString strGrade1 (0, "(222mm x 44mm)", T("Grade 1"));
strGrade1.setReadOnly(TRUE);
PropDouble dG1LessThan (0, 200, "G1 Less than");
PropDouble dG1ReduceLess (1, 1, "G1 Less Reduce in");
PropDouble dG1GreaterThan (2, 362, "G1 Greater than");
PropDouble dG1ReduceGreater (3, 1, "G1 Greater Reduce in");
PropDouble dG1ReduceBetween (4, 1, "G1 Otherwise Reduce in");

PropString strGrade2 (1, "(195mm x 38mm)", T("Grade 2"));
strGrade2.setReadOnly(TRUE);
PropDouble dG2LessThan (5, 200, "G2 Less than");
PropDouble dG2ReduceLess (6, 1, "G2 Less Reduce in");
PropDouble dG2GreaterThan (7, 362, "G2 Greater than");
PropDouble dG2ReduceGreater (8, 1, "G2 Greater Reduce in");
PropDouble dG2ReduceBetween (9, 1, "G2 Otherwise Reduce in");

PropString strGrade3 (2, "(140mm x 38mm)", T("Grade 3"));
strGrade3.setReadOnly(TRUE);
PropDouble dG3LessThan (10, 200, "G3 Less than");
PropDouble dG3ReduceLess (11, 1, "G3 Less Reduce in");
PropDouble dG3GreaterThan (12, 362, "G3 Greater than");
PropDouble dG3ReduceGreater (13, 1, "G3 Greater Reduce in");
PropDouble dG3ReduceBetween (14, 1, "G3 Otherwise Reduce in");

PropString strGrade4 (3, "(89mm x 38mm)", T("Grade 4"));
strGrade4.setReadOnly(TRUE);
PropDouble dG4LessThan (15, 200, "G4 Less than");
PropDouble dG4ReduceLess (16, 1, "G4 Less Reduce in");
PropDouble dG4GreaterThan (17, 362, "G4 Greater than");
PropDouble dG4ReduceGreater (18, 1, "G4 Greater Reduce in");
PropDouble dG4ReduceBetween (19, 1, "G4 Otherwise Reduce in");



if (_bOnInsert)
{
	showDialogOnce();
	PrEntity ssE("select a set of beams", Beam());
	Beam ssBeams[0];
	if (ssE.go())
	{
		ssBeams = ssE.beamSet();
	}
	_Beam.append(ssBeams);
	return;
}	
//Array of the porpeties  **dHeightValid & dWidthValid ** must have the same length
double dHeightValid[]={222, 195, 140, 89};
double dWidthValid[]={44, 38, 38, 38};
double dLessThan[]={dG1LessThan, dG2LessThan, dG3LessThan, dG4LessThan};
double dReduceLess[]={dG1ReduceLess, dG2ReduceLess, dG3ReduceLess, dG4ReduceLess};
double dGreaterThan[]={dG1GreaterThan, dG2GreaterThan, dG3GreaterThan, dG4GreaterThan};
double dReduceGreater[]={dG1ReduceGreater, dG2ReduceGreater, dG3ReduceGreater, dG4ReduceGreater};
double dReduceBetween[]={dG1ReduceBetween, dG2ReduceBetween, dG3ReduceBetween, dG4ReduceBetween};

Beam arBm[0];
for (int b=0; b<_Beam.length(); b++)
{
	String strId = _Beam[b].name("hsbId");
	if (arHsbId.find(strId)!=-1)
	{

		arBm.append(_Beam[b]);
	}
}



if (dHeightValid.length()!=dHeightValid.length())
{
	reportMessage(T("The dHeightValid & dWidthValid arrays need to have the length"));
	return;
}

for (int i=0; i<arBm.length(); i++)
{
	int nIndex=-1;
	double dHeight=arBm[i].dH();
	double dWidth=arBm[i].dW();
	for (int j=0; j<dHeightValid.length(); j++)
	{
		if (abs(dHeight-dHeightValid[j])<U(1))
		{
			if (abs(dWidth-dWidthValid[j])<U(1))
			{
				nIndex=j;
				break;
			}
			else
			{
				reportMessage(T("This beam is not a valid Dwang"));
			}
		}
	}
	if (nIndex==-1)
		continue;
	if(arBm[i].dL()<dLessThan[nIndex]) //Less Than
	{
		Vector3d vX=arBm[i].vecX();
		Point3d ptExt[]=arBm[i].realBody().extremeVertices(vX);
		Cut ctLeft(ptExt[0]+vX*(dReduceLess[nIndex]*0.5), -vX);
		Cut ctRight(ptExt[ptExt.length()-1]-vX*(dReduceLess[nIndex]*0.5), vX);
		arBm[i].addToolStatic(ctLeft, 1);
		arBm[i].addToolStatic(ctRight, 1);
		continue;
	}
	else if(arBm[i].dL()>dGreaterThan[nIndex]) //Greater Than
	{
		Vector3d vX=arBm[i].vecX();
		Point3d ptExt[]=arBm[i].realBody().extremeVertices(vX);
		Cut ctLeft(ptExt[0]+vX*(dReduceGreater[nIndex]*0.5), -vX);
		Cut ctRight(ptExt[ptExt.length()-1]-vX*(dReduceGreater[nIndex]*0.5), vX);
		arBm[i].addToolStatic(ctLeft, 1);
		arBm[i].addToolStatic(ctRight, 1);
		continue;
	}
	else //Between Than
	{
		Vector3d vX=arBm[i].vecX();
		Point3d ptExt[]=arBm[i].realBody().extremeVertices(vX);
		Cut ctLeft(ptExt[0]+vX*(dReduceBetween[nIndex]*0.5), -vX);
		Cut ctRight(ptExt[ptExt.length()-1]-vX*(dReduceBetween[nIndex]*0.5), vX);
		arBm[i].addToolStatic(ctLeft, 1);
		arBm[i].addToolStatic(ctRight, 1);
		continue;
	}
}

eraseInstance();





#End
#BeginThumbnail






#End
