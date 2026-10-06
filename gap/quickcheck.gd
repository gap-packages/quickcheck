#
# QuickCheck: Randomised Testing for GAP Functions
#
#! @Chapter Introduction
#!
#! QuickCheck is a property-based testing package for GAP that automatically
#! validates functions against randomly generated inputs. The package can either
#! verify that a function consistently returns 'true' across inputs, or confirm
#! that two functions produce identical results for the same inputs.
#!
#! The strength of QuickCheck lies in its ability to rapidly test functions with
#! diverse inputs, including edge cases that are often overlooked in manual testing,
#! such as empty lists, trivial groups, or boundary values. By generating hundreds
#! of test cases automatically, QuickCheck helps discover bugs and inconsistencies
#! that might not be apparent from inspecting code or writing traditional tests.
#!
#! This approach is particularly valuable for mathematical algorithms and group
#! theory implementations where exhaustive testing is impractical.
#!
#! @Chapter Tutorial
#!
#! @Chapter Functionality
#!
#!
#! @Section Methods
#!
#! This section will describe the methods of QuickCheck


#! @Description
#! Create a random object as described by
#! <A>ObjectDescription</A> of size at most <A>limit</A>
#! using <A>RandomSource</A>. How <A>limit</A> is interpreted
#! will vary depending on the type of object.
#! @Arguments ObjectDescription, RandomSource, limit
DeclareGlobalFunction("QC_MakeRandomArgument");


#! @Description
#! Run tests on <A>function</A> with arguments as described
#! in <A>arguments</A>.
#! @Arguments arguments, function[, config]
DeclareGlobalFunction("QC_Check");

#! @Description
#! Check that, given the same list of arguments as described in <A>arguments</A>,
#! functionL and function return the same value.
#! @Arguments arguments, functionL, functionR[, config]
DeclareGlobalFunction("QC_CheckEqual");

#! @Description
#! Return the function called, and arguments given, if the most recent call to
#! `QC_Check` or `QC_CheckEqual` failed on a particular input.
#!
#! Returns a record containing <A>args</A> (the arguments) and a function `func`
#! (if `QC_Check` failed) or a list of functions `funcs` (if `QC_CheckEqual` failed).
#! Returns <K>false</K> otherwise.
#! @Arguments
DeclareGlobalFunction("QC_LastFailure");


#! @Description
#! Rerun the last test which failed, as given by <Ref Func="QC_LastFailure"/>.
#! This is most useful if a test in a '.tst' file failed, as this will allow the
#! test to enter the break loop. Returns <K>fail</K> if <Ref Func="QC_LastFailure"/>
#! returns <K>false</K>.
#! @Arguments
DeclareGlobalFunction("QC_RerunLastFailure");

#! @Description
#! Set config options for QuickCheck globally, by passing a record. It is not required
#! to set all options.
#!
#! Current options are:
#!  * <C>tests</C>: Number of tests to run (default 500)
#!  * <C>limit</C>: The size of the largest object to create (default 9)
#!  * <C>ramp</C>: Number of tests, including skipped ones, to run at each size
#!    before increasing it (default 30)
#!  * <C>seed</C>: Initial random seed (default 1)
#!  * <C>catchErrors</C>: If <K>true</K>, an error in the tested function counts
#!    as a failure; if <K>false</K>, it enters the break loop (default <K>true</K>)
#!
#! @Arguments config
DeclareGlobalFunction("QC_SetConfig");


#! @Description
#! Get the current global configuration for QuickCheck, as a record
#! @Arguments
DeclareGlobalFunction("QC_GetConfig");


DeclareCategory("IsQCSkip", IsObject);

#! @Description
#! A function tested by <Ref Func="QC_Check"/> or <Ref Func="QC_CheckEqual"/>
#! can return <C>QC_Skip</C> if its arguments do not satisfy its requirements
#! (for example, if it needs an intransitive group, or an integer which is not prime).
#! Skipped tests do not count as failures or towards the number of tests.
#! To avoid infinite loops, if 100 times the requested number of tests
#! are skipped, the check stops and returns <K>false</K>.
DeclareGlobalName("QC_Skip");

#! @Description
#! Register <A>gen</A> as a generator for arguments described by the filter
#! <A>filter</A>. <A>gen</A> is called as <C>gen(rs, limit)</C>, where <A>rs</A> is a
#! random source and <A>limit</A> a positive integer bounding the size of the value.
#! It is up to <A>gen</A> to decide how to interpret <A>limit</A>.
#! Smaller values of <A>limit</A> are used first, so simple inputs are tested
#! before complex ones.
#! Values not in <A>filter</A> are discarded and regenerated, with an error
#! after 100 attempts. This lets a generator serve a more specific filter, for
#! example an abelian permutation group when only a <A>gen</A> for permutation
#! groups has been installed.
#! @Arguments filter, gen
DeclareGlobalFunction("QC_RegisterFilterGen");

#! @Section Argument descriptions
#!
#! An argument description is either a filter with a registered generator
#! (see <Ref Func="QC_RegisterFilterGen"/>), or a function <C>gen(rs, limit)</C>.
#! The functions below build descriptions from other descriptions.

#! @Description
#! Describes a list of between 0 and <C>limit</C> values described by <A>desc</A>.
#! @Arguments desc
#! @BeginExampleSession
#! gap> QC_Check([QC_ListOf(QC_PairOf(IsPosInt))],
#! >             l -> ForAll(l, p -> Length(p) = 2 and ForAll(p, IsPosInt)));
#! true
#! @EndExampleSession
DeclareGlobalFunction("QC_ListOf");

#! @Description
#! Describes a list of <A>len</A> values described by <A>desc</A>.
#! @Arguments desc, len
DeclareGlobalFunction("QC_FixedLengthListOf");

#! @Description
#! Describes a list of length two, whose entries are described by <A>desc</A>.
#! @Arguments desc
DeclareGlobalFunction("QC_PairOf");

#! @Description
#! Describes a set of between 0 and <C>limit</C> values described by <A>desc</A>.
#! @Arguments desc
DeclareGlobalFunction("QC_SetOf");

#! @Description
#! Describes a random element of the collection <A>coll</A>. This ignores
#! <C>limit</C>.
#! @Arguments coll
DeclareGlobalFunction("QC_ElementOf");

#! @Section Permutation groups
#!
#! The generator for <C>IsPermGroup</C> mixes the families below with
#! trivial, symmetric, alternating, cyclic, Sylow and regular groups and
#! random subgroups of transitive groups. It moves each group onto random
#! points of <C>[1..limit]</C>, so groups often fix some of these points.
#! The descriptions below can be used to test a particular kind of group.
#! Each describes groups on at most <C>limit</C> points, or on the fewest
#! points such a group needs if that is more.

#! @Description
#! Describes a group from the library of transitive groups, acting on
#! <C>[1..k]</C>.
#! @Arguments rs, limit
DeclareGlobalFunction("QC_TransitivePermGroup");

#! @Description
#! Describes a group from the library of primitive groups, acting on
#! <C>[1..k]</C>.
#! @Arguments rs, limit
DeclareGlobalFunction("QC_PrimitivePermGroup");

#! @Description
#! Describes a transitive imprimitive group acting on <C>[1..k]</C>, with
#! <C>k</C> at least 4: a group from the library of transitive groups, a
#! wreath product in its imprimitive action or a transitive subgroup of
#! one, a diagonal of two copies of a transitive group, or the action of a
#! small group on the cosets of a subgroup.
#! @Arguments rs, limit
DeclareGlobalFunction("QC_ImprimitivePermGroup");

#! @Description
#! Describes a direct product of two groups described by <C>IsPermGroup</C>
#! on complementary sets of points of <C>[1..n]</C>, with <C>n</C> at
#! least 2. The group is intransitive on <C>[1..n]</C>, but need not be on
#! the points it moves.
#! @Arguments rs, limit
DeclareGlobalFunction("QC_IntransitivePermGroup");

#! @Description
#! Describes a group described by <A>desc</A>, conjugated by a random
#! permutation of <C>[1..limit]</C>.
#! @Arguments desc
DeclareGlobalFunction("QC_OnRandomPoints");

#! @Description
#! Describes a pair <C>[G, H]</C> of a group <C>G</C> described by
#! <A>desc</A> and a subgroup <C>H</C> of <C>G</C>: <C>G</C> itself, the
#! trivial group, or generated by random elements of <C>G</C>.
#! @Arguments desc
#! @BeginExampleSession
#! gap> QC_Check([QC_SubgroupPairOf(QC_ImprimitivePermGroup)],
#! >             p -> IsSubgroup(p[1], p[2]));
#! true
#! @EndExampleSession
DeclareGlobalFunction("QC_SubgroupPairOf");

#! @Description
#! Describes a pair of permutation groups, one of them described by
#! <A>desc</A>, in one of several relationships, which tend to exercise
#! special cases: equal groups, a group and a subgroup in either order, a
#! symmetric group and a subgroup, conjugate groups, a group and a group
#! containing it, or two unrelated groups.
#! @Arguments desc
DeclareGlobalFunction("QC_PermGroupPairOf");

#! @Description
#! Describes a pair <C>[G, G^x]</C> of a group <C>G</C> described by
#! <A>desc</A> and a conjugate of it by a random permutation.
#! @Arguments desc
DeclareGlobalFunction("QC_ConjugatePairOf");

## For private data
BindGlobal("_QC", rec());
