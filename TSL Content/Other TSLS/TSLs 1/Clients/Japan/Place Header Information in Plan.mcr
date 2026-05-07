#Version 7
#BeginDescription
This TSL will place the Header Description in both Plan and on the elevation of the Header itself.

Modify by: Roberto Hallo, rh@hsb-cad.com, Date: 2007/Jan/29





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents

PropString dimstyle (0,_DimStyles,"Dimension Style");

if (_bOnInsert) {
  _Element.append(getElement());
 
  return;
}


Element el = _Element[0];
CoordSys csEl = el.coordSys();
 _Pt0 =el.ptOrg();//getPoint();
ElemText elTexts[] = el.elemTexts();

//Asign element vectors
Vector3d vx = el.vecX();
Vector3d vy = el.vecY();
Vector3d vz = el.vecZ();

Display autotext (-1);
autotext.dimStyle(dimstyle);

String arStrText[0];//element code
Point3d ptDraw[0];//Draw point

if (_Element.length()<1) return;


for (int i = 0; i <elTexts.length(); i++)
{
	Point3d textorig = elTexts[i].ptOrg();
   
  	String eltext = elTexts[i].text();
    	String textCode = elTexts[i].code();
    	String textSubCode = elTexts[i].subCode();

    	String Text = eltext;//+textCode+textSubCode;
   	
	if(textCode=="WINDOW" && textSubCode == "HEADER")
	{
		arStrText.append(Text);
		ptDraw.append(textorig);
	}
	
}//next i

Opening opAll[] = el.opening();//Collect all openings of walls
	
	//---------------------------2007/01/29
	for(int k = 0; k <opAll.length(); k++)
	{
		int Flag=TRUE;
		
		for(int l =0; l < ptDraw.length(); l++)
		{
			if(abs(vx.dotProduct(opAll[k].coordSys().ptOrg()- ptDraw[l])) < U(80))
			{
				Flag=FALSE;
			}//end if
		}//next l 
		if (Flag)
		{
			OpeningSF openSF = (OpeningSF)opAll[k];
			double dd = openSF.heightRough();
			if (openSF.bIsValid()) 
			{
			arStrText.append(openSF.descrPlate());
			ptDraw.append(opAll[k].coordSys().ptOrg()+vy*openSF.heightRough());
			}//end if
		}//end if
	}//next k

//Asign the information
for ( int x = 0;  x < opAll.length(); x++)
		{
			//Vectors for text
			Vector3d vecTextX = vx;
			Vector3d vecTextY = vy;
			Vector3d vecTextZ = vz;
		
			Point3d ptOpening = opAll[x].coordSys().ptOrg();
					
			
			int Position=0;// 2006/06/19; rh@hsb-cad.com					
		
			if (ptDraw.length()>1)
			{
				double dDist=1000000;
				for (int n=0; n<ptDraw.length(); n++)
				{
					ptDraw[n].vis(3);
					if(dDist>abs(el.vecX().dotProduct(ptOpening-ptDraw[n])))
					{
						dDist=abs(el.vecX().dotProduct(ptOpening-ptDraw[n]));
						Position=n;
					}
				}//next n
				String sText1 =arStrText[Position];//Element code
				Vector3d vZ = vx.crossProduct(_ZW);
				autotext.draw( sText1, ptDraw[Position], vx,vZ, 1,-3, _kDevice); 
			}
			else
			{
				Position=0;
				String sText1 =arStrText[Position];//Element code
				Vector3d vZ = vx.crossProduct(_ZW);
				autotext.draw( sText1, ptDraw[Position], vx,vZ, 1, -2, _kDevice); 
			}//end if
		
		}//next x
		
		assignToElementGroup(el, TRUE,-5, 'I');
	



#End
#BeginThumbnail



#End
