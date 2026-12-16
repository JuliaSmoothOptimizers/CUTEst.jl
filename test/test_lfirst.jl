# HS74 has linear and nonlinear constraints; with lfirst = false, the linear ones are not listed first.
# HS71 has only nonlinear constraints (issue #493).
@testset "Linear/nonlinear Jacobian blocks of $problem with lfirst = $lfirst" for problem in
                                                                                   ("HS74", "HS71"),
  lfirst in (true, false)

  nlp = CUTEstModel{Float64}(problem; lfirst = lfirst)
  @test nlp.meta.nnln > 0
  x = nlp.meta.x0 .+ 0.1
  J = jac(nlp, x)
  Jlin = sparse(jac_lin_structure(nlp)..., jac_lin_coord(nlp, x), nlp.meta.nlin, nlp.meta.nvar)
  Jnln = sparse(jac_nln_structure(nlp)..., jac_nln_coord(nlp, x), nlp.meta.nnln, nlp.meta.nvar)
  @test Jlin ≈ J[nlp.meta.lin, :]
  @test Jnln ≈ J[nlp.meta.nln, :]
  @test jac_nln(nlp, x) ≈ J[nlp.meta.nln, :]
  @test cons_nln(nlp, x) ≈ cons(nlp, x)[nlp.meta.nln]
  finalize(nlp)
end
