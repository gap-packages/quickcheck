#@local rs, limit, seed, G, n, p, a, b
gap> START_TEST("permgroups.tst");

# Each family has its defining property and respects the degree bound
gap> ForAll([1 .. 12], limit -> ForAll([1 .. 4], function(seed)
>   local rs, G, n;
>   rs := RandomSource(IsMersenneTwister, 100 * limit + seed);
>   G := QC_TransitivePermGroup(rs, limit);
>   n := Maximum(1, LargestMovedPoint(G));
>   if n > limit or not IsTransitive(G, [1 .. n]) then return false; fi;
>   G := QC_PrimitivePermGroup(rs, limit);
>   n := Maximum(1, LargestMovedPoint(G));
>   if n > limit or not IsPrimitive(G, [1 .. n]) then return false; fi;
>   G := QC_ImprimitivePermGroup(rs, limit);
>   n := LargestMovedPoint(G);
>   if n > Maximum(limit, 4) or not IsTransitive(G, [1 .. n])
>      or IsPrimitive(G, [1 .. n]) then
>     return false;
>   fi;
>   G := QC_IntransitivePermGroup(rs, limit);
>   if LargestMovedPoint(G) > Maximum(limit, 2)
>      or IsTransitive(G, [1 .. Maximum(limit, 2)]) then
>     return false;
>   fi;
>   G := QC_MakeRandomArgument(IsPermGroup, rs, limit);
>   return IsPermGroup(G) and LargestMovedPoint(G) <= limit;
> end));
true

# Degrees beyond the transitive groups library
gap> rs := RandomSource(IsMersenneTwister, 1);;
gap> ForAll([1 .. 10], i -> LargestMovedPoint(QC_ImprimitivePermGroup(rs, 70)) <= 70);
true

# The relational descriptions
gap> QC_Check([QC_SubgroupPairOf(IsPermGroup)], p -> IsSubgroup(p[1], p[2]));
true
gap> QC_Check([QC_ConjugatePairOf(QC_ImprimitivePermGroup)], p ->
>   RepresentativeAction(SymmetricGroup(Maximum(Concatenation(
>                          List(p, LargestMovedPoint), [1]))),
>                        p[1], p[2]) <> fail, rec(tests := 100));
true
gap> QC_Check([QC_PermGroupPairOf(IsPermGroup)], p -> ForAll(p, IsPermGroup));
true
gap> QC_Check([QC_OnRandomPoints(QC_TransitivePermGroup)],
>   G -> IsTransitive(G, MovedPoints(G)));
true

# The same random source gives the same groups
gap> a := QC_MakeRandomArgument(QC_PermGroupPairOf(IsPermGroup),
>                               RandomSource(IsMersenneTwister, 7), 10);;
gap> b := QC_MakeRandomArgument(QC_PermGroupPairOf(IsPermGroup),
>                               RandomSource(IsMersenneTwister, 7), 10);;
gap> a = b;
true

#
gap> STOP_TEST("permgroups.tst");
