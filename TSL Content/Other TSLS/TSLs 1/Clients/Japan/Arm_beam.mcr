#Version 7
#BeginDescription
Modified by: Santiago Ramíez (sr@hsb-cad.com)
date:(19/Jul/2007) 
version 1.2
comments: Tachimizu type modification.


Modified by: Santiago Ramíez (sr@hsb-cad.com)
date:(21/May/2007) 
version 1.1
comments: Tachimizu type creation.

v:1.0: initial version (17/April/2007) 
Author: Santiago Ramíez (sr@hsb-cad.com)



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
U(1,"mm");

int nCntrl=0;
PropDouble dBmWidth(1,U(38),T("Beam Width"));
PropDouble dBmHeight(2,U(140),T("Beam Heigth"));

String strError = ("\n"+T("Male depth can not be used!"));

if(_bOnInsert){
		_Beam.append(getBeam(T("Select the Border Beam perpendicular to the rafter")));
		_Beam.append(getBeam(T("Select the Border beam paralell to the rafter")));
		_Beam.append(getBeam(T("Select the Rafter Beam")));

		//_Pt0 = getPoint(T("select insertion point"));
		showDialog();
		return;
}


Beam bm[0];
if (_Beam.length() < 3)
	return;
	
if(_Map.hasInt("nCntrl"))    // checking if the map has a control variable
{
	int nAux=_Map.getInt(("nCntrl"));
//	if(nAux==1)
		//return;
}

Beam bmBorder1=_Beam[0];
Beam bmBorder2=_Beam[1];
Beam bmRafter=_Beam[2];

Element el=bmRafter.element();

Group gpElRoof=el.elementGroup();

String strGpName=gpElRoof.namePart(1);

Group grAll[] = Group().subGroups(TRUE);  //obtain all the grups


Beam bmTotal[0];  //all the beams in the roof

for(int k=0;k<grAll.length();k++)
{
	if(grAll[k].namePart(1)==strGpName)   
	{
		Entity arEnt[] = grAll[k].collectEntities( TRUE, ElementRoof(), _kModelSpace);
		for(int u=0;u<arEnt.length();u++)
		{
			Element elaux=arEnt[u].element();
			bmTotal.append(	elaux.beam());      
		}
	}
}


for(int h=0;h<bmTotal.length()-1;h++)
{
	for(int j=0;j<bmTotal.length();j++)
	{
		if(bmTotal[h]==bmTotal[j])   // if is the same remove it
		{
			bmTotal.removeAt(j);
		}
	}
}

//--------element  coordSyst

CoordSys cs;
Vector3d vxElR, vyElR, vzElR;
Point3d ptOrgElR;

cs=(el.coordSys());
vxElR=(el.coordSys().vecX());	
vyElR=(el.coordSys().vecY());
vzElR=(el.coordSys().vecZ());	
ptOrgElR=(el.coordSys().ptOrg());		


Vector3d vecYroof=bmRafter.vecD(vzElR);
//_Pt0=ptOrgElR;

Line lnBm1(bmBorder1.ptCen(),bmBorder1.vecX());
Line lnBm2(bmBorder2.ptCen(),bmBorder2.vecX());
Point3d ptRefe=lnBm1.closestPointTo(lnBm2);
Vector3d vecXCkB1=(ptRefe-bmBorder1.ptCen());
Vector3d vecXBmBorder1=bmBorder1.vecX();
if(vecXBmBorder1.dotProduct(vecXCkB1)<0)
{
	vecXBmBorder1=-vecXBmBorder1;				//x Border 1
}

//vecXBmBorder1.vis(bmBorder1.ptCen(),1);

Vector3d vecXCkB2=(ptRefe-bmBorder2.ptCen());
Vector3d vecXBmBorder2=bmBorder2.vecX();
if(vecXBmBorder2.dotProduct(vecXCkB2)<0)
{
	vecXBmBorder2=-vecXBmBorder2;			//x Border 2
}
//vecXBmBorder2.vis(bmBorder2.ptCen(),1);


Vector3d vecYBmBorder1=bmBorder1.vecD(vzElR);
if(vecYBmBorder1.dotProduct(vzElR)<0)					
{
	vecYBmBorder1=-vecYBmBorder1;						// y border 1
}
//vecYBmBorder1.vis(bmBorder1.ptCen(),2);

Vector3d vecYBmBorder2=bmBorder2.vecD(vzElR);
if(vecYBmBorder2.dotProduct(vzElR)<0)					
{
	vecYBmBorder2=-vecYBmBorder2;						// y border 2
}
vecYBmBorder2.vis(bmBorder2.ptCen(),2);


Vector3d vecZBmBorder1=vecXBmBorder1.crossProduct(vecYBmBorder1);
if(vecZBmBorder1.dotProduct(vecXBmBorder2)>0)					
{
	vecZBmBorder1=-vecZBmBorder1;						// z border 1
}
vecZBmBorder1.vis(bmBorder1.ptCen(),3);

Vector3d vecZBmBorder2=vecXBmBorder2.crossProduct(vecYBmBorder2);
if(vecZBmBorder2.dotProduct(vecXBmBorder1)>0)					
{
	vecZBmBorder2=-vecZBmBorder2;						// z border 2
}
//vecZBmBorder2.vis(bmBorder2.ptCen(),3);
vecYBmBorder2.vis(bmBorder2.ptCen(),2);



//---------measures of border beams
//---1
double dHBmBorder1=bmBorder1.dH();
double dWBmBorder1=bmBorder1.dW();
//---2
double dHBmBorder2=bmBorder2.dH();
double dWBmBorder2=bmBorder1.dW();

//-------top points in the border beams 

Point3d ptTopBorder1=bmBorder1.ptCen()+vecYBmBorder1*dHBmBorder1*.5+vecZBmBorder1*dWBmBorder1*.5;
Point3d ptTopBorder2=bmBorder2.ptCen()+vecYBmBorder2*dHBmBorder2*.5+vecZBmBorder2*dWBmBorder2*.5;
//------line top side of the borders
Line lnTopB1(ptTopBorder1,vecXBmBorder1);
Line LnTopB2(ptTopBorder2,vecXBmBorder2);

_Pt0=lnTopB1.closestPointTo(LnTopB2);

Point3d ptXX=_Pt0;
ptXX.vis();

//------ arm beams X vector
Vector3d vecXArmBm=-vecXBmBorder1+(-vecXBmBorder2);
vecXArmBm.normalize();
//vecXArmBm.vis(_Pt0,7);

//------ arm beams1 Z vector
Vector3d vecZArm1=vecXArmBm.crossProduct(vecYroof);

if(vecZArm1.dotProduct(vecZBmBorder1)>0)
{
	vecZArm1=-vecZArm1;
}

//------ arm beams2 Z vector
Vector3d vecZArm2=vecXArmBm.crossProduct(vecYroof);
if(vecZArm2.dotProduct(vecZBmBorder2)>0)
{
	vecZArm2=-vecZArm2;
}
vecZArm1.vis(_Pt0,7);
vecZArm2.vis(_Pt0,7);


//vxElR.vis(_Pt0,1);
//vyElR.vis(_Pt0,2);
//vzElR.vis(_Pt0,3);


//Arm beam1  creation
Beam BmArm1;
Body bd1(_Pt0,vecXArmBm,vecYroof,vecZArm1,U(600),dBmHeight,dBmWidth,1,-1,1);
//bd1.vis(3);
BmArm1.dbCreate(_Pt0,vecXArmBm,vecYroof,vecZArm1,U(600),dBmHeight,dBmWidth,1,-1,1);

//Arm beam2  creation
Beam BmArm2;
//Body bd2(_Pt0,vecXArmBm,vecYroof,vecZArm2,U(600),dBmHeight,dBmWidth,1,-1,1);
//bd2.vis(3);
BmArm2.dbCreate(_Pt0,vecXArmBm,vecYroof,vecZArm2,U(600),dBmHeight,dBmWidth,1,-1,1);



Cut ct1 (_Pt0,-vecZBmBorder1);
BmArm1.addToolStatic(ct1);


Cut ct2 (_Pt0,-vecZBmBorder2);
BmArm2.addToolStatic(ct2);

BmArm1.stretchDynamicTo(bmRafter);
BmArm2.stretchDynamicTo(bmRafter);


//--------assign the new Arm beam to the element
BmArm1.assignToElementGroup(el,TRUE,0,'E');
BmArm2.assignToElementGroup(el,TRUE,0,'E');


//---------creation of the body with two arms bems
Body bdTotalArm=BmArm1.realBody()+BmArm2.realBody();
bdTotalArm.vis(3);

//BmArm1.dbErase();
//BmArm2.dbErase();



Beam BmTot;
BmTot.dbCreate(bdTotalArm);


//central line of the total beam
Line lnCenBmTot(BmTot.ptCen(),BmTot.vecX());
//------------------------------------------------------------

//--------finding the beams with intersection with arms beasm
for(int i=0;i<bmTotal.length();i++)    //ArBmElR
{
	if(bmTotal[i].envelopeBody().hasIntersection(bdTotalArm))
	{
		Line lnCenInt(bmTotal[i].ptCen(),bmTotal[i].vecX());
		Point3d ptInt=lnCenBmTot.closestPointTo(lnCenInt);
		ptInt.vis(1);
		Beam BmEx1=bmTotal[i].dbSplit(ptInt,ptInt);   //split intersection beam
		BmEx1.assignToElementGroup(el,TRUE,0,'E'); //assign the new bm to the element
		
		bmTotal[i].stretchDynamicTo(BmTot);   //strech the spliting beams to the arm beams
		BmEx1.stretchDynamicTo(BmTot);		
	}	
}
nCntrl=1;
_Map.setInt("nCntrl",nCntrl);

BmTot.dbErase();  //erase the total beam 
eraseInstance();






#End
#BeginThumbnail



#End
