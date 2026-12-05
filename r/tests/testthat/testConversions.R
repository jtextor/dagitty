

test_that("lavaan conversion omits fixed zero edges", {
	skip_if_not_installed("lavaan")

	sigma <- matrix(0.5, 3, 3)
	diag(sigma) <- 1
	dimnames(sigma) <- list(c("X","M","Y"),c("X","M","Y"))
	model <- "Y ~ M
 M ~ X
 X ~ 0*Y"
	fit <- lavaan::sem(model, sample.cov=sigma, sample.nobs=100)
	table <- lavaan::parTable(fit)
	table$est[table$lhs == "M" & table$op == "~"] <- 0

	for( x in list(fit, table, lavaan::lavaanify(model), model) ){
		e <- edges( lavaanToGraph(x) )
		expect_setequal( paste(e$v,e$w), c("X M","M Y") )
	}

	x <- lavaanToGraph("Y ~ 0*X
 V ~ 2*U")
	e <- edges(x)
	expect_setequal( names(x), c("X","Y","U","V") )
	expect_equal( paste(e$v[e$e == "->"],e$w[e$e == "->"]), "U V" )
})

test_that("parsing / serializing", {
	small1 <- dagitty('dag {A -> {S[e]} -> {T[o]}}')
	expect_equal(toString(small1,"dagitty.old"), "A 1\nS E\nT O\n\nA S\nS T")
	expect_equal(graphType("pag{}"),"pag")	
})

test_that("different serializers", {
	g <- dagitty("{a[pos=\"0,0\"]}->{b[pos=\"1,0\"]}")
	expect_equal(toString(dagitty("a->b"),"bnlearn"),"[a][b|a]")
	expect_equal(toString(dagitty("a->b"),"edgelist"),"[('a','b')]")
	expect_true( startsWith( toString(g,"singular"), 
		"ring r = 0,(babb,aaab),(dp(1),lp);\nideal i = aaab - (babb);\noption(redSB);" ) )
	expect_true( endsWith( toString(g,"lavaan"), "b~a\n" ) )
} )

