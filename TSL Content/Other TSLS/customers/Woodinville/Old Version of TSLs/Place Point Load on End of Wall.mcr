#Version 7
#BeginDescription
Select the TSL
Enter the number of additional Studs you need
Pick the Wall to add them to
Pick Close to the end of the wall
Pick Ok to the dialog Box.
REM * Set the Set to a Module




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
//mk:12-9-04: Set TSL to be used as a Method of adding Point Loads to the end of a Panel. Just specify how many extra Studs you need.
//gs:1-8-04:Creation of Original TSL.





PropDouble cutWidth(0,(1),"Number of Studs you want to add: ");
//PropDouble cutHeight(1,U(175),"Height Of Cut On Element");

//	Select Element And A Point
if (_bOnInsert)
	{showDialog();
	_Element.append(getElement());
	_Pt0 = getPoint("Select End of Panel you want to place Point Load on");
	};//1

//	If There Is A Element Selected, Continue. Otherwise Quit
if (_Element.length() == 0)
	{//2
	eraseInstance();return;
	};//2

//	Set Element And Element Co-Ordinate System
Element el = _Element[0];
CoordSys csEl = el.coordSys();

if (_bOnElementConstructed || _bOnInsert || _bOnRecalc)
{//3
//	Create Array Of All Beams In The Element, Get Center Point Of Element
	Beam arBm[] = el.beam();
	Point3d ptElc;
	ptElc.setToAverage(el.plOutlineWall().vertexPoints(true));
//	Set Vector Directions Of The Element
	Vector3d vecXX = csEl.vecX();
	Vector3d vecYY = csEl.vecY();
	if (vecXX.dotProduct(_Pt0-ptElc) < 0) vecXX=-vecXX;

//	Create An Array Of All Vertical Beams, Sort Them, If None, Quit
Beam arVStuds[] = vecXX.filterBeamsPerpendicularSort(arBm);
if (arVStuds.length() == 0) return;
//	Get Width Of Last Beam In Array
Beam bmLast = arVStuds[arVStuds.length()-1];
double dDLast = bmLast.dD(vecXX);

//	Calculate The Number Of Studs That Would Be Equal To The Width
//	Of The Area To Be Cut
double bmMax = (cutWidth );
//double bmMax = (cutWidth) / dDLast;
//	Set Beam Add To True. 
int bAdd = TRUE;
if (arVStuds.length() >1)
{//4
//	Get Second Last Stud, And Its Width. Create An Array Of All Horizontal Beams.
  	Beam bmSecLast = arVStuds[arVStuds.length()-2];
	double dDSecLast = bmSecLast.dD(vecXX);	
	Beam arHStuds[] = vecYY.filterBeamsPerpendicularSort(arBm);

//	For All The Horizontal Studs, Get Distance From Right Of Horizontal Studs To Right Of Last Vertical Stud
	for (int h=0; h<arHStuds.length(); h++)
	{
	Beam allHBeams = arHStuds[h];
	double studHDist =  vecXX.dotProduct(bmLast.ptCen() - allHBeams.ptCen()) - allHBeams.dL()/2 - bmLast.dD(vecXX)/2;
	double nogginDist = vecXX.dotProduct(bmLast.ptCen() - bmSecLast.ptCen());
//	If Horizontal Stud Falls Within Area To Be Cut, Then Erase The Horizontal Stud.
	if (studHDist < cutWidth & allHBeams.dL() < nogginDist) allHBeams.dbErase();
	}


//	For All The Vertical Studs, Get The Distance Between The Right Of The Stud 
//	And The Right Of The Last Stud. If It Falls Within Area To Be Cut, Then Erase The Vertical Stud.
	for (int c=0; c<arVStuds.length() - 1; c++)
	{
	Beam allBeams = arVStuds[c];
	double studDist =  vecXX.dotProduct(bmLast.ptCen() - allBeams.ptCen()) - (allBeams.dD(vecXX)/2 + bmLast.dD(vecXX)/2);
	if (studDist < cutWidth) allBeams.dbErase();
	}

  	double studSpace = vecXX.dotProduct(bmLast.ptCen() - bmSecLast.ptCen());
	if (studSpace < (dDLast * 1.5 + dDSecLast * 0.5))
		bAdd = FALSE;
}//4



_Beam.setLength(0);
//_Beam.append(bmLast);

if (bAdd)
{//5
  //Body bd = bmLast.envelopeBody();
  //bd.transformBy(-dDLast * vecXX);bd.vis(1);
for (int b=0; b<cutWidth; b++) 
{//6
   	Beam bmNew = bmLast.dbCopy();
	bmNew.transformBy(-dDLast * vecXX*(b+1));

 // _Beam[b].addTool(ct);
 _Beam.append(bmNew);

}//6


 

}//5

}//3			 // if on construct
if (_bOnInsert) return; 

// add the cuts to the beams at top of the frame - U(300)
// first detect top of the frame
PLine plRings[] = el.profBrutto(0).allRings();
if (plRings.length()==0) 
{//7		 // no top can be found !!
  return;
}//7
Point3d pnts[] = plRings[0].intersectPoints(_Pt0,-csEl.vecY());
if (pnts.length()==0) // no points found
  return;
Point3d ptTop = pnts[0]; // -vecY will order the points from top to bottom, so top has index 0

//Cut ct(ptTop - cutHeight*csEl.vecY(), csEl.vecY());
//for (int b=0; b<_Beam.length(); b++) 
{//8
 // _Beam[b].addTool(ct);
}//8





#End
#BeginThumbnail






#End
