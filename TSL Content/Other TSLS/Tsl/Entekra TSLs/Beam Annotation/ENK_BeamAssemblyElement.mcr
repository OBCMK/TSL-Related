#Version 8
#BeginDescription

1.0 06/07/2021 First version of tsl to assign beams and sheets to zones in an element that holds a beam assembly. Author: Anno Sportel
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

// #Versions
// 1.0 06/07/2021 First version of tsl to assign beams and sheets to zones in an element that holds a beam assembly. Author: Anno Sportel


if (_bOnInsert)
{
	PrEntity entitySelectionSet(T("|Select a set of entities to include in the beam assembly|. ") + T("|Note|: ") + T("|this selection set must include an element|."), Entity());
	if (entitySelectionSet.go())
	{
		_Entity = entitySelectionSet.set();
	}
	
	_Beam.append(getBeam("|Select a beam as center piece|."));
	return;
}

if (_Beam.length() == 0)
{
	reportWarning(T("|No valid center piece found|!"));
	eraseInstance();
	return;
}

Element el;
Beam centerPiece = _Beam[0];
for (int e = 0; e < _Entity.length();e++)
{
	Element entElement = (Element)_Entity[e];
	if (entElement.bIsValid())
	{
		el = entElement;
		break;
	}
}

if (!el.bIsValid())
{
	reportWarning(T("|No valid element found|!"));
	eraseInstance();
	return;
}

CoordSys elementCoordsys = el.coordSys();
Vector3d elementX = elementCoordsys.vecX();
Vector3d elementY = elementCoordsys.vecY();
Vector3d elementZ = elementCoordsys.vecZ();

Point3d referencePointFront = centerPiece.ptCenSolid() + elementZ * 0.5 * centerPiece.dD(elementZ);
Point3d referencePointBack = centerPiece.ptCenSolid() - elementZ * 0.5 * centerPiece.dD(elementZ);

referencePointFront.vis(1);
referencePointBack.vis(3);

for (int e = 0; e < _Entity.length();e++)
{
	Entity ent = _Entity[e];
	if (ent.handle() == el.handle() || ent.handle() == centerPiece.handle()) continue;
	
	GenBeam entGenBeam = (GenBeam)ent;
	if ( ! entGenBeam.bIsValid()) continue;
	Point3d entityOrigin = entGenBeam.ptCenSolid();
	entityOrigin.vis(2);
	
	if (elementZ.dotProduct(entityOrigin - referencePointFront) > 0)
	{
		ent.assignToElementGroup(el, true, 1, 'Z');
	}
	else if (elementZ.dotProduct(entityOrigin - referencePointBack) < 0)
	{
		ent.assignToElementGroup(el, true, -1, 'Z');
	}
	else
	{
		ent.assignToElementGroup(el, true, 0, 'Z');
	}
}

_Pt0 = centerPiece.ptCenSolid();

eraseInstance();
return;
#End
#BeginThumbnail

#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="First version of tsl to assign beams and sheets to zones in an element that holds a beam assembly." />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="0" />
      <str nm="DATE" vl="7/6/2021 11:22:26 AM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End