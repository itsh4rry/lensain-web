package com.lensain.controller;

import com.lensain.util.DBConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/addresses")
public class AddressesServlet extends HttpServlet {
    @Override protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession s=req.getSession(false);
        if(s==null||s.getAttribute("userId")==null){resp.sendRedirect(req.getContextPath()+"/login");return;}
        List<Map<String,Object>> rows=new ArrayList<>();
        try(Connection c=DBConnection.getConnection();PreparedStatement p=c.prepareStatement("SELECT recipient_name,phone,address_line,district,city,province,postal_code,created_at FROM addresses WHERE user_id=? ORDER BY created_at DESC")){
            p.setLong(1,((Number)s.getAttribute("userId")).longValue());
            try(ResultSet r=p.executeQuery()){while(r.next()){Map<String,Object> m=new HashMap<>();for(String k:List.of("recipient_name","phone","address_line","district","city","province","postal_code","created_at"))m.put(k,r.getObject(k));rows.add(m);}}
        }catch(SQLException e){getServletContext().log("Gagal memuat alamat",e);resp.sendError(500,"Alamat tidak dapat dimuat.");return;}
        req.setAttribute("addresses",rows);req.getRequestDispatcher("/WEB-INF/views/addresses.jsp").forward(req,resp);
    }
}
