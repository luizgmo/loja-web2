<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="edu.ifsp.loja.controllers.produto.BuscarProdutoForm" %>
<%@ page import="edu.ifsp.loja.controllers.produto.ProdutoDTO" %>
<%@ page import="edu.ifsp.loja.util.StringUtil" %>
<%@ page import="java.util.List" %>

<%
BuscarProdutoForm form = (BuscarProdutoForm)request.getAttribute("form");
int currentPage   = form.getPage();
int pageSize      = form.getPageSize();
int totalRecords  = (Integer)request.getAttribute("totalRecords");
int totalPages    = (int)Math.ceil((double)totalRecords / pageSize);
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Loja Web2</title>
<style>
  .pagination { display: flex; align-items: center; gap: 6px; margin-top: 12px; }
  .pagination a {
    display: inline-block; padding: 4px 10px;
    border: 1px solid #ccc; border-radius: 4px;
    text-decoration: none; color: inherit;
  }
  .pagination a.current { font-weight: bold; background: #eee; }
  .pagination a.disabled {
    pointer-events: none; opacity: 0.35; cursor: default;
  }
  .pagination-info { font-size: 0.9em; color: #555; margin-top: 4px; }
  th.sortable { cursor: pointer; user-select: none; }
  th.sortable:hover { background: #f0f0f0; }
</style>
<script>
function gotoPage(page) {
  const form = document.querySelector('#search-form');
  form.querySelector('input[name="page"]').value = page;
  form.submit();
}

function movePage(offset) {
  const currentPage = <%= currentPage %>;
  const totalPages  = <%= totalPages %>;
  const next = currentPage + offset;
  if (next < 1 || next > totalPages) return;
  gotoPage(next);
}

// ordenar preços crescentes ou decrescente
let priceSortAsc = true;

function sortByPrice() {
  const tbody = document.querySelector('#results-table tbody');
  const rows  = Array.from(tbody.querySelectorAll('tr'));

  rows.sort(function(a, b) {
    const priceA = parseFloat(a.cells[2].textContent.replace(',', '.')) || 0;
    const priceB = parseFloat(b.cells[2].textContent.replace(',', '.')) || 0;
    return priceSortAsc ? priceA - priceB : priceB - priceA;
  });

  rows.forEach(function(row) { tbody.appendChild(row); });

  const th = document.getElementById('th-preco');
  th.textContent = 'Preço ' + (priceSortAsc ? '▲' : '▼');

  priceSortAsc = !priceSortAsc;
}
</script>
</head>
<body>
  <h1>Buscar produtos</h1>

  <form id="search-form" method="get"
        action="<%= request.getContextPath() %>/produto/buscar">
    <label for="descricao">Descrição: </label>
    <input type="text" name="descricao" id="descricao"
           value="<%= StringUtil.emptyIfNull(form.getDescricao()) %>">
    <br>

    <label for="preco-minimo">Preço Mínimo: </label>
    <input type="number" name="precoMinimo" id="preco-minimo"
           value="<%= form.getPrecoMinimo() %>">
    <br>

    <label for="preco-maximo">Preço Máximo: </label>
    <input type="number" name="precoMaximo" id="preco-maximo"
           value="<%= form.getPrecoMaximo() %>">
    <br>

	<!-- seleçao de quantidade de registros por pagina: 5 10 20 ou 50
		atualiza automaticamente conforme é alterado -->
    <label for="page-size">Registros por página: </label>
    <select name="pageSize" id="page-size"
            onchange="document.querySelector('input[name=page]').value=1; this.form.submit();">
      <% for (int opt : new int[]{5, 10, 20, 50}) { %>
        <option value="<%= opt %>" <%= opt == pageSize ? "selected" : "" %>>
          <%= opt %>
        </option>
      <% } %>
    </select>
    <br>

    <input type="hidden" name="page" value="1">
    <button type="submit">Buscar</button>
  </form>

  <%
  if (request.getAttribute("produtos") != null) {
    List<ProdutoDTO> produtos = (List<ProdutoDTO>)request.getAttribute("produtos");
  %>

	<!-- informaçoes da pagina: pagina atual/n de paginas total/ n de registros encontrados -->
  <p class="pagination-info">
    Página <strong><%= currentPage %></strong> de <strong><%= totalPages %></strong>
    — <strong><%= totalRecords %></strong> registros encontrados
  </p>

  <table id="results-table" border="1">
    <thead>
      <tr>
        <th>ID</th>
        <th>Descrição</th>
        <th id="th-preco" class="sortable" onclick="sortByPrice()">Preço ▲▼</th>
      </tr>
    </thead>
    <tbody>
      <% for (ProdutoDTO p : produtos) { %>
      <tr>
        <td><%= p.id() %></td>
        <td><%= p.descricao() %></td>
        <td><%= p.preco() %></td>
      </tr>
      <% } %>
    </tbody>
  </table>

<!-- barra de navegacao de paginacao -->
  <nav class="pagination">

    <% if (currentPage > 1) { %>
      <a href="#" onclick="gotoPage(1)">&laquo; Primeira</a>
    <% } %>

    <% if (currentPage > 1) { %>
      <a href="#" onclick="movePage(-1)">&lsaquo; Anterior</a>
    <% } %>

    <% for (int p = 1; p <= totalPages; p++) { %>
      <a href="#" onclick="gotoPage(<%= p %>)"
         class="<%= p == currentPage ? "current" : "" %>">
        <%= p %>
      </a>
    <% } %>

    <% if (currentPage < totalPages) { %>
      <a href="#" onclick="movePage(1)">Próxima &rsaquo;</a>
    <% } %>

    <% if (currentPage < totalPages) { %>
      <a href="#" onclick="gotoPage(<%= totalPages %>)">Última &raquo;</a>
    <% } %>

  </nav>

  <%
  } else {
  %>
  <p>Nenhum resultado encontrado para os critérios informados.</p>
  <%
  }
  %>

</body>
</html>