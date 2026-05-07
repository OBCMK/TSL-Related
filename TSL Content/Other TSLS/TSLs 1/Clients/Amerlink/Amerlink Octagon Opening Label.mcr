#Version 7
#BeginDescription
v: 1.2 bugfix on map  Date: 2007/Jun/8  Author: Roberto Hallo (rh@hsb-cad.com)
v: 1.1 bugfix  Date: 2007/Jun/8  Author: Roberto Hallo (rh@hsb-cad.com)
v: 1.0 initial version  Date: 2007/May/31  Author: Roberto Hallo (rh@hsb-cad.com)




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
//Units
Unit (1,"inch");

//Alfabet
String strLabel [] = {"A","B","C","D","E","F","G","H","I","J","K","L","M","N","O","P","Q","R","S","T","U","V","W","X","Y","Z"};

if(_bOnInsert)
{
	//Allow to select a set of openings
	PrEntity ssE(T("Please select a set of Openings "),Opening());
 		if (ssE.go())
		{
 			Entity ents[0];
 			ents = ssE.set();
 			for (int i = 0; i < ents.length(); i++ )
			 {
 				Opening op = (Opening)ents[i];
 				_Opening.append(op);
 			 }
	
 		if (ents.length()== 0)eraseInstance();
 		}

	return;		
}

Opening opAllOp [0];

opAllOp=_Opening;


//Filter to have only the octagon windows
for(int i = 0; i<opAllOp.length(); i++)
{
	Opening opAux = opAllOp[i];
	PLine plAux = opAux.plShape();
	plAux.vis(1);
	Point3d ptAux [] = plAux.vertexPoints(1);
	if(ptAux.length() != 8)
	{
		opAllOp.removeAt(i);
		i--;
	}
	
}


CoordSys cs = opAllOp[0].coordSys();
_Pt0 = cs.ptOrg();


int naux = 0;

for (int i = 0; i< opAllOp.length(); i++)
{
	Element el = opAllOp[i].element();
	ElementLog elL = (ElementLog) el;
	if(!elL.bIsValid() ) break;
	
	Vector3d vx = elL.vecX();
	Vector3d vy = elL.vecY();
	Vector3d vz = elL.vecZ();
	
	Beam arLogs [] = elL.beam();
	
	
	PLine plOp = opAllOp[i].plShape();
	
	Point3d ptOpHor [] = plOp.vertexPoints(1);
	Line lnOpHor (opAllOp[i].coordSys().ptOrg(),vx);
	ptOpHor = lnOpHor.projectPoints(ptOpHor );
	ptOpHor = lnOpHor.orderPoints(ptOpHor );
	double dOpW = abs(vx.dotProduct( ptOpHor[0] - ptOpHor [ptOpHor.length()-1 ] ));
	
	Point3d ptOpVer [] = plOp.vertexPoints(1);
	Line lnOpVer (opAllOp[i].coordSys().ptOrg(),vy);
	ptOpVer = lnOpVer.projectPoints(ptOpVer);
	ptOpVer = lnOpVer.orderPoints(ptOpVer);
	double dOpH = abs(vy.dotProduct(ptOpVer [0] - ptOpVer [ptOpVer.length()-1 ] ));
	ptOpHor[0].vis();
	Body bdOp (ptOpHor[0]+ vx*U(1), vx,vy,vz, dOpW-U(2), dOpH, el.dBeamWidth(), 1,1,-1);
	bdOp.vis();
	Point3d ptBdCen = bdOp.ptCen();
	ptBdCen.vis();
	Beam arLogsOp [] = bdOp.filterGenBeamsIntersect(arLogs);
	
	//Order the Logs to assign the correct leter
	//Recognizing the top Beams
	Beam bmNewTop [0];
	for(int j = 0; j<arLogsOp.length(); j++ )
	{
		if(vy.dotProduct(ptBdCen - arLogsOp[j].ptCen()) < 0)		bmNewTop.append(arLogsOp[j]);
	}
	
	//Swaping in el.vecX direction
	for(int j = 0; j<bmNewTop.length()-1; j++ )
	{
		if(vx.dotProduct(ptBdCen - bmNewTop[j].ptCen()) < 0)	
		{
			bmNewTop.swap(j, j+1);
			break;
		}
	}
	
	//Recognizing the bottom beam
	Beam bmNewBot;
	for(int j = 0; j<arLogsOp.length(); j++ )
	{
		if(vy.dotProduct(ptBdCen - arLogsOp[j].ptCen()) > 0)		bmNewBot =arLogsOp[j];		
		
	}
	
	//Logs empty
	arLogsOp.setLength(0);
	
	//Assign the new beams ordered
	arLogsOp = bmNewTop;
	arLogsOp.append(bmNewBot );
	
	//Asign the correct label to each Log
	for(int k = naux; k <naux+3; k++)
	{
		Map mapLog1 = arLogsOp[0].subMap("AMERLINK");
		mapLog1.setString("NOTCH_2",strLabel[k]);
		arLogsOp[0].setSubMap("AMERLINK", mapLog1);
		
		Map mapLog2 = arLogsOp[1].subMap("AMERLINK");
		mapLog2.setString("NOTCH_1",strLabel[k+1]);
		arLogsOp[1].setSubMap("AMERLINK", mapLog2);
		
		Map mapLog3 = arLogsOp[2].subMap("AMERLINK");
		
		for (int j=0; j<mapLog3.length(); j++)
		{
			if (mapLog3.keyAt(j)=="TOP_CUT_LOC")
			{
				mapLog3.removeAt(j, TRUE);
				mapLog3.removeAt(j+1, TRUE);
				mapLog3.removeAt(j+2, TRUE);
				j+=2;
			}
		}

		mapLog3.setString("TOP_CUT_LOC",strLabel[k+2]);
		mapLog3.setString("TOP_CUT_LENGTH"," ");
		mapLog3.setString("TOP_CUT_DEPTH"," ");
		
		arLogsOp[2].setSubMap("AMERLINK", mapLog3);
		
		String str = strLabel[k];
		String str2= strLabel[k+1];
		String str3 = strLabel[k+2];
		
		naux = naux + 3;
		break;

	}
	
		
}


//Display 
double dSize = U(1);
Display dspl (1);
PLine pl1(_ZW);
PLine pl2(_ZW);
pl1.addVertex(_Pt0+cs.vecX()*dSize);
pl1.addVertex(_Pt0-cs.vecX()*dSize);
pl2.addVertex(_Pt0-cs.vecZ()*dSize);
pl2.addVertex(_Pt0+cs.vecZ()*dSize);
pl2.addVertex(_Pt0);
pl2.addVertex(_Pt0+cs.vecY()*dSize);
pl2.addVertex(_Pt0-cs.vecY()*dSize);

dspl.draw(pl1);
dspl.draw(pl2);




#End
#BeginThumbnail




#End
