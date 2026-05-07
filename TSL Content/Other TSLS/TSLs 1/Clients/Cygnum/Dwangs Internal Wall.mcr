#Version 7
#BeginDescription
v:1.2 Bug Fix    Date: 22-Jun-2006 Author: Alberto Jena (aj@hsb-cad.com)
v:1.1 Allow to set the height of the dwangs   Date: 20-Jun-2006 Author: Alberto Jena (aj@hsb-cad.com)
v:1.0 Initial Version   Date: 16-Jun-2006 Author: Alberto Jena (aj@hsb-cad.com)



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
// basics and props
U(1,"mm");

PropString sCode(0,"J;K;E",T("Internal Wall Dwangs"));
String sListOfCodes = sCode+";";
sListOfCodes.makeUpper();
String arSCode[0];
int nIndexCode = 0; 
int sIndexCode = 0;
while(sIndexCode < sListOfCodes.length()-1){
  String sTokenCode = sListOfCodes.token(nIndexCode);
	sTokenCode.makeUpper();
  nIndexCode++;
  if(sTokenCode.length()==0){
    sIndexCode++;
    continue;
  }
  sIndexCode = sListOfCodes.find(sTokenCode,0);

  arSCode.append(sTokenCode);
}

PropDouble Height (0, U(38), "Dwangs Height");
PropDouble Width (1, U(89), "Dwangs Width");
PropDouble dDist (2, U(10), "Minimun Distance between studs");
PropDouble dHeightWall (3, U(1228), "Height of the Dwangs");

// pegs
String strListYN[] = {T( "Yes"), T("No")}; 
PropString strStaggered (1,strListYN,T("Staggered"), 1);
int bStaggered = strStaggered == T("Yes");

//_bOnInsert
if( _bOnInsert ){
	showDialogOnce();
	PrEntity ssE(T("Select a set of elements"),Element());
	if( ssE.go() ){
		Element elem[0];
		elem = ssE.elementSet();
		for( int i = 0; i < elem.length(); i++ )
		{
			Element el = (ElementWall)elem[i]; // cast the entity to a element
			_Element.append(el);
		}
	}
	return;
}//end be on insert

//check number of elements
//reportNotice("\n"+_Element.length());
if(_Element.length()==0)
{
	reportMessage("\n"+T("No element found"));
	eraseInstance(); 
	return;
}

Element el[0];

for (int i=0; i<_Element.length(); i++)
{
	Element el1 = _Element[i];
	String aux=el1.code();
	if (!el1.bIsValid())
		continue;
	if (arSCode.find(el1.code())>=0)
	{
		ElementWall elWall = (ElementWall) el1;
		if (elWall.bIsValid())
			el.append(el1);
	}
}
//reportNotice("\n"+el.length());

//double dHeightWall=Unit(1228,"mm");
double dHeightBase=Unit(38,"mm");


//loop for all the elements
for (int i=0; i<el.length(); i++)
{
	if(el[i].beam().length()<1)
		return;
		
	/*ElementWallSF elWall = (ElementWallSF) el[i];
	if (elWall.bIsValid())
		if (elWall.forceLevelDetail()==0)
			dHeightBase=Unit(38,"mm");
		else
			dHeightBase=0;*/
				
	//verify that have beams in the element

	//Take the vertical beams
	Beam arBmVerPrev[] = el[i].vecX().filterBeamsPerpendicularSort(el[i].beam());
	Beam arBmHor[] = el[i].vecY().filterBeamsPerpendicularSort(el[i].beam());
	if (arBmVerPrev.length()<1||arBmHor.length()<1)
		continue;

	_Pt0=el[i].ptOrg();
	Plane plnFront (el[i].ptOrg(), el[i].vecZ());
	//look for the base beam
	Plane plnFloor (arBmHor[0].ptCen()-el[i].vecY()*(arBmHor[0].dD(el[i].vecY())*0.5), el[i].vecY());


	//look for the beams that arelonger that 1200mm
	Beam arBmVer[0];
	for (int j=0; j<arBmVerPrev.length(); j++)
	{
		if(arBmVerPrev[j].dL()>Unit(1300,"mm"))
		{
			arBmVer.append(arBmVerPrev[j]);
		}
	}
	if (arBmVer.length()<1)
		continue;
	
	//collect the openings of the element and made a body with these
	Opening op[] = el[i].opening();
	Body bdOp[0];
	for (int j=0; j<op.length(); j++)
	{
		bdOp.append(Body (op[j].plShape(), el[i].vecZ()*Unit(1000,"mm"), 0));
		bdOp[j].vis(2);
	}
	

	int aux2 = arBmVer.length();
	int nStager=0;
	//loop all the beams
	for (int j=0; j<arBmVer.length()-1; j++)
	{
		//made a staggered
		int aux=1;
		if (bStaggered)
		{
			
			if (nStager%2>0)
				aux=-1;
		}
		else
			aux=0;
			
		
		//verify that the beams are too close
		if (abs(el[i].vecX().dotProduct(arBmVer[j].ptCen()-arBmVer[j+1].ptCen()))>(arBmVer[j].dD(el[i].vecX())*0.5)+(arBmVer[j+1].dD(el[i].vecX())*0.5)+U(dDist))
		{
			LineSeg ls (arBmVer[j].ptCen(), arBmVer[j+1].ptCen());
			Point3d ptFront = Line(ls.ptMid(), el[i].vecZ()).intersect(plnFront, 0);
			Point3d ptCreate = Line(ptFront, el[i].vecY()).intersect(plnFloor, 0);
			ptCreate=ptCreate+el[i].vecY()*(dHeightWall);
			//ptCreate=ptCreate+el[i].vecY()*(dHeightWall+dHeightBase);
			
			Body bdBm (ptCreate, el[i].vecX(), el[i].vecY(), el[i].vecZ(), Unit(10,"mm"), U(Height), U(Width), 0, aux, -1);
			bdBm.vis(2);
			if (bdOp.length()>=1)
			{
				for (int k=0; k<bdOp.length(); k++)
				{
					if (bdOp[k].hasIntersection(bdBm)==FALSE)
					{
						Beam bm;
						bm.dbCreate(ptCreate, el[i].vecX(), el[i].vecY(), el[i].vecZ(), Unit(10,"mm"), U(Height), U(Width), 0, aux, -1);
						bm.stretchDynamicTo(arBmVer[j]);
						bm.stretchDynamicTo(arBmVer[j+1]);
						bm.setColor(31);
						Entity ent[]=bm.eToolsConnected();
						if (ent.length()>0)
							for (int l=0; l <ent.length(); l++)
								ent[l].assignToElementGroup(el[i], TRUE, 0, 'T');

						bm.assignToElementGroup(el[i], TRUE, 0, 'E');
						nStager++;
						//reportNotice("\n"+"Beam");
						//_Map.setEntity("bm"+i+j,bm);
						//bm.assignToElementGroup(el[i],TRUE,0,'E');
					}
				}
			}
			else
			{
				Beam bm;
				bm.dbCreate(ptCreate, el[i].vecX(), el[i].vecY(), el[i].vecZ(), Unit(10,"mm"), U(Height), U(Width), 0, aux, -1);
				bm.stretchDynamicTo(arBmVer[j]);
				bm.stretchDynamicTo(arBmVer[j+1]);
				Entity ent[]=bm.eToolsConnected();
				if (ent.length()>0)
					for (int l=0; l <ent.length(); l++)
						ent[l].assignToElementGroup(el[i], TRUE, 0, 'T');
				bm.setColor(31);
				bm.assignToElementGroup(el[i], TRUE, 0, 'E');
				nStager++;
			}
		}
	}
}

eraseInstance();





#End
#BeginThumbnail




#End
