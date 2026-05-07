#Version 7
#BeginDescription
//Modified: Santiago Ramírez, sr@hsb-cad.com
//Date: 2007/Feb/28
//Version: 1.3
comment:          -bug fixed.


//Modified: Santiago Ramírez, sr@hsb-cad.com
//Date: 2007/Feb/27
//Version: 1.2

//Modified: Santiago Ramírez, sr@hsb-cad.com
//Date: 2006/Jul/25
//Version: 1.1


v:1.0: initial version (21/Jul/2006) 
Author: Santiago Ramírez (sr@hsb-cad.com)




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
//v:1.0: initial version (21/Jul/2006) 
//Author: Santiago Ram?ez (sr@hsb-cad.com)

//Modified: Santiago Ram?ez, sr@hsb-cad.com
//Date: 2006/Jul/25
//Version: 1.1


U(1,"mm");

//Properties

String strYesNo[]= {T("No"), T("Yes")};
PropString strDisplay (0,strYesNo, T("Display Model"), 0);


String strNumPanel[]={T("Left"),T("Right"),T("Both")};
PropString prNumPanel(1,strNumPanel,T("Hanger Location"));
int nOrdering=strNumPanel.find(prNumPanel);



PropInt nColor (0,171,T("Color"));


if( _bOnInsert )
{
	
	PrEntity ssE(T("Select  element /s"),Element());
	if( ssE.go() ){
		Element elem[0];
		elem = ssE.elementSet();
		for( int i = 0; i < elem.length(); i++ )
		{
			Element el = (Element)elem[i]; // cast the entity to a element    
			_Element.append(el);
		}
	}
	showDialog();
	return;
}

// restrict color index
if (nColor > 255 || nColor < -1) nColor.set(171);

Element elW[0];
Element el[0];
double asd=_Element.length() ;

// declare standards
if (_Element.length() ==0)
{
	reportMessage("\n"+T("The Tsl needs unless ONE Intersected walls"));
	eraseInstance();
	return;
}
	
_Pt0=_Element[0].ptOrg();	
//get elements
double aswd=_Element.length();

for(int i=0;i<_Element.length();i++)
{
	if(_Element[i].bIsKindOf(Wall()))
	elW.append(_Element[i]); 
//	setDependencyOnEntity(_Element[i]);
}

//validating wall   89???
for (int i=0;i<elW.length();i++)
{
	double  asd=elW[i].dPosZOutlineBack();
	if( abs(elW[i].dPosZOutlineBack())==U(89))
		el.append(elW[i]);
}
		
CoordSys cs[0];
Vector3d vx[0], vy[0], vz[0];
Point3d ptOrg[0];
	
for (int i=0; i<el.length(); i++)
{
	cs.append(el[i].coordSys());
	vx.append(el[i].coordSys().vecX());	
	vy.append(el[i].coordSys().vecY());
	vz.append(el[i].coordSys().vecZ());	
	ptOrg.append(el[i].coordSys().ptOrg());		
}



if(el.length()>0)
{
	for (int i=0; i<el.length(); i++)
	{
		TslInst tsli[]=el[i].tslInst();
		for(int i=0;i<tsli.length();i++)
		{
			if(tsli[i].bIsKindOf(TslInst()))
			{
				//TSL
				if(tsli[i].scriptName()=="LH - 204-206")//&&tsli[i].handle()==_ThisInst.handle())
				{
					//reportNotice ("\n"+"borra");
					tsli[i].dbErase();
				}
			}
		}

		
		Opening op[0];
		Opening opVal[0];
		
		//collect openings
		op.append(el[i].opening());
		if(op.length()!=0)
		{
			for(int j=0;j<op.length();j++)
			{
				//valid openings
				if(   abs(op[j].width())<U(1000))
					opVal.append(op[j]);
			}
		}
			
		if(opVal.length()>0)
		{			
			double x=opVal.length();
			for(int k=0;k<opVal.length();k++)
			{	
				Beam  bmMpH[0];
				Beam  bmMpV[0];
				
				//Array of beams on the elements
				Beam bmVert[]= (vx[i]).filterBeamsPerpendicularSort(el[i].beam());
				Beam bmHor[]= (vy[i]).filterBeamsPerpendicularSort(el[i].beam());	
				
				//body for the opening
				PLine plaux(opVal[k].plShape());
				PlaneProfile ppAux(plaux);
				ppAux.shrink(-U(40));
				PLine plOpAux[]=ppAux.allRings();
				Body bdAux(plOpAux[0],vz[i]*U(89),-1);
									
				bdAux.vis(3);
				//horizontal and vertical beams intersected				
				Beam  bmHorizInt[]=bdAux.filterGenBeamsIntersect(bmHor);
				Beam bmVertInt[]=bdAux.filterGenBeamsIntersect(bmVert);
						
				
				for(int h=0;h<bmHorizInt.length();h++)
				{
					//beams with metal part
					if(bmHorizInt[h].type()==_kHeader)
						bmMpH.append(bmHorizInt[h]);
				}
				
				Beam bmKing[0];
				for(int v=0;v<bmVertInt.length();v++)
				{
					//beams with metal part
					if(bmVertInt[v].type()==_kKingStud)
					{
						bmKing.append(bmVertInt[v]);
					}
					//	bmMpV.append(bmVertInt[v]);
				}
				
				for(int i=0;i<bmMpH.length();i++)
				{
					bmMpH[i].stretchDynamicTo(bmKing[0]);
					bmMpH[i].stretchDynamicTo(bmKing[1]);
				}				
				
				int asd=bmKing.length();
				//left position
				if(nOrdering==0)
				{
					bmMpV.append(bmKing[0]);
					Body bd=bmMpV[0].envelopeBody();
					bd.vis(1);
				}
				
				if(nOrdering==1)
				{
					bmMpV.append(bmKing[1]);
					Body bd=bmMpV[0].envelopeBody();
					bd.vis(4);

				}
				if(nOrdering==2)
				{
					bmMpV.append(bmKing[0]);
					bmMpV.append(bmKing[1]);
					
					Body bdL=bmMpV[0].envelopeBody();
					Body bdR=bmMpV[1].envelopeBody();
					bdL.vis(1);
					bdR.vis(4);
				}
				
				double d =bmMpV.length();
				//cloning TSL	
				if(bmMpH.length()>0 && bmMpV.length()>0)
				{
					if(  abs(bmMpH[0].dD(vy[i])  ) ==U(89)  ||  abs(bmMpH[0].dD(vy[i]) )==U(140))
					{
						for(int p=0;p<bmMpV.length();p++)
						{
							
							TslInst tsl;
							String sScriptName= "LH - 204-206"; // name of the script;
							Vector3d vecUcsX = _XW;
							Vector3d vecUcsY = _YW;
							Entity lstEnts[0];
							Beam lstBeams[0];
							Point3d lstPoints[0];
							int lstPropInt[0];
							double lstPropDouble[0];
							String lstPropString[0];
						
							lstEnts.setLength(0);
							lstEnts.append(el[i]);
							lstBeams.setLength(0);
							lstBeams.append(bmMpH[0]);
							lstBeams.append(bmMpH[1]);
							lstBeams.append(bmMpV[p]);
							lstPropString.append(strDisplay );
							tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
						}
					}
				}
			}
		}
		
		
		
		
		//Display something
		double dSize = Unit(25, "mm");
		Vector3d vecDip1=(el[i].vecX()+el[i].vecZ());
		Vector3d vecDip2=(-el[i].vecX()+el[i].vecZ());

		Point3d ptDraw = el[i].ptOrg();
		Display dspl (1);
		PLine pl1(_ZW);
		PLine pl2(_ZW);
		PLine pl3(_ZW);
		pl1.addVertex(ptDraw+el[i].vecY()*dSize);
		pl1.addVertex(ptDraw-el[i].vecY()*dSize);
		pl2.addVertex(ptDraw-vecDip1*dSize);
		pl2.addVertex(ptDraw+vecDip1*dSize);
		pl3.addVertex(ptDraw-vecDip2*dSize);
		pl3.addVertex(ptDraw+vecDip2*dSize);

		dspl.draw(pl1);
		dspl.draw(pl2);
		dspl.draw(pl3);
		
		
		
		
	}
}


//eraseInstance();


#End
#BeginThumbnail

#End
